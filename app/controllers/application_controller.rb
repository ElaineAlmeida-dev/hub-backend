class ApplicationController < ActionController::API
  include ApiErrorHandler

  before_action :set_cors_headers

  private

  def set_cors_headers
    response.headers['Access-Control-Allow-Origin'] = '*'
    response.headers['Access-Control-Allow-Methods'] = 'GET, POST, PUT, PATCH, DELETE, OPTIONS, HEAD'
    response.headers['Access-Control-Allow-Headers'] = 'Origin, Content-Type, Accept, Authorization, X-Requested-With'
    response.headers['Access-Control-Allow-Credentials'] = 'false'
    response.headers['Access-Control-Max-Age'] = '86400'
  end

  def render_success(data = nil, message = 'Success', status = :ok)
    response = { message: message }
    response[:data] = data if data
    render json: response, status: status
  end

  def render_error(message, details = nil, status = :bad_request)
    response = { error: message }
    response[:details] = details if details
    render json: response, status: status
  end
end
