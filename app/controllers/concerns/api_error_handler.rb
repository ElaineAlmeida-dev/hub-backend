module ApiErrorHandler
  extend ActiveSupport::Concern

  included do
    rescue_from ActiveRecord::RecordNotFound, with: :handle_not_found
    rescue_from ActiveRecord::RecordInvalid, with: :handle_validation_error
    rescue_from ActionController::ParameterMissing, with: :handle_parameter_missing
    rescue_from StandardError, with: :handle_internal_error
  end

  private

  def handle_not_found(exception)
    render json: {
      error: 'Not Found',
      message: 'Resource not found',
      details: exception.message
    }, status: :not_found
  end

  def handle_validation_error(exception)
    render json: {
      error: 'Validation Failed',
      message: 'The provided data is invalid',
      details: exception.record.errors.full_messages
    }, status: :unprocessable_entity
  end

  def handle_parameter_missing(exception)
    render json: {
      error: 'Bad Request',
      message: 'Required parameter missing',
      details: exception.message
    }, status: :bad_request
  end

  def handle_internal_error(exception)
    Rails.logger.error "Internal Server Error: #{exception.message}"
    Rails.logger.error exception.backtrace.join("\n")
    
    render json: {
      error: 'Internal Server Error',
      message: Rails.env.production? ? 'Something went wrong' : exception.message
    }, status: :internal_server_error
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
