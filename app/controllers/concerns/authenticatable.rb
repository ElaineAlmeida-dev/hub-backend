module Authenticatable
  extend ActiveSupport::Concern

  included do
    before_action :authenticate_user!
    rescue_from JWT::DecodeError, with: :handle_jwt_error
    rescue_from JWT::ExpiredSignature, with: :handle_jwt_error
  end

  private

  def authenticate_user!
    token = extract_token
    return render_unauthorized unless token

    payload = JWT.decode(token, jwt_secret, true, algorithm: 'HS256').first
    @current_user = User.find(payload['user_id'])
  rescue JWT::DecodeError, JWT::ExpiredSignature, ActiveRecord::RecordNotFound
    render_unauthorized
  end

  def current_user
    @current_user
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
      exp: 24.hours.from_now.to_i,
      iat: Time.current.to_i
    }
    JWT.encode(payload, jwt_secret, 'HS256')
  end

  def render_unauthorized
    render json: { error: 'Unauthorized', message: 'Invalid or expired token' }, 
           status: :unauthorized
  end

  def handle_jwt_error(exception)
    render json: { error: 'JWT Error', message: exception.message }, 
           status: :unauthorized
  end
end
