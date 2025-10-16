class Api::V1::BaseController < ApplicationController
  include Authenticatable
  include Authorizable
  include ApiErrorHandler

  before_action :set_default_response_format
  before_action :log_request
  before_action :authenticate_user!

  private

  def set_default_response_format
    request.format = :json
  end

  def log_request
    Rails.logger.info "API Request: #{request.method} #{request.path} - User: #{current_user&.id} - IP: #{request.remote_ip}"
  end

  def paginate_collection(collection, per_page: 20)
# Usar will_paginate se disponível, senão usar limit/offset
    if collection.respond_to?(:paginate)
      collection.paginate(page: params[:page] || 1, per_page: per_page)
    else
      page = (params[:page] || 1).to_i
      collection.limit(per_page).offset((page - 1) * per_page)
    end
  end

  def render_paginated_collection(collection, serializer_class = nil)
    paginated = paginate_collection(collection)
    
    response_data = {
      data: serializer_class ? serialize_collection(paginated, serializer_class) : paginated,
      pagination: {
        current_page: params[:page] || 1,
        total_pages: paginated.respond_to?(:total_pages) ? paginated.total_pages : 1,
        total_count: paginated.respond_to?(:total_entries) ? paginated.total_entries : paginated.count,
        per_page: params[:per_page] || 20
      }
    }

    render json: response_data
  end

  def serialize_collection(collection, serializer_class)
    if serializer_class.respond_to?(:new)
      collection.map { |item| serializer_class.new(item).as_json }
    else
      collection.map { |item| serializer_class.new(item).serializable_hash }
    end
  end

  def render_collection(collection, serializer_class = nil)
    data = serializer_class ? serialize_collection(collection, serializer_class) : collection
    render_success(data)
  end

  def render_resource(resource, serializer_class = nil, status = :ok, message: nil)
    if serializer_class
      if serializer_class.respond_to?(:new)
        data = serializer_class.new(resource).as_json
      else
        data = serializer_class.new(resource).serializable_hash
      end
    else
      data = resource
    end
    render_success(data, message: message, status: status)
  end

  def current_user
    @current_user
  end

  def authenticate_user!
    token = extract_token
    return render_unauthorized unless token

    begin
      payload = JWT.decode(token, jwt_secret, true, algorithm: 'HS256').first
      @current_user = User.find(payload['user_id'])
    rescue JWT::DecodeError, JWT::ExpiredSignature, ActiveRecord::RecordNotFound
      render_unauthorized
    end
  end

  def extract_token
    auth_header = request.headers['Authorization']
    return nil unless auth_header&.start_with?('Bearer ')

    auth_header.split(' ').last
  end

  def jwt_secret
    Rails.application.credentials.secret_key_base
  end

  def generate_jwt_token(user)
    payload = {
      user_id: user.id,
      email: user.email,
      exp: 72.hours.from_now.to_i,
      iat: Time.current.to_i
    }
    JWT.encode(payload, jwt_secret, 'HS256')
  end

  def render_unauthorized
    render json: { error: 'Unauthorized', message: 'Invalid or expired token' }, 
           status: :unauthorized
  end

  def render_success(data, message: nil, status: :ok)
    response = { data: data }
    response[:message] = message if message.present?
    render json: response, status: status
  end

  def render_error(message, details = nil, status: :unprocessable_entity)
    response = { error: message }
    response[:details] = details if details.present?
    render json: response, status: status
  end
end
