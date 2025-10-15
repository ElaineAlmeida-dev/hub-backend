# Configure Lograge for structured logging
Rails.application.configure do
  config.lograge.enabled = true
  config.lograge.formatter = Lograge::Formatters::Json.new

  # Custom fields to include in logs
  config.lograge.custom_payload do |controller|
    {
      user_id: controller.current_user&.id,
      user_email: controller.current_user&.email,
      ip: controller.request.remote_ip,
      user_agent: controller.request.user_agent,
      request_id: controller.request.request_id
    }
  end

  # Ignore certain parameters from logs
  config.lograge.ignore_actions = [
    'Rails::HealthController#show',
    'Api::V1::HealthController#check'
  ]

  # Custom options for specific controllers
  config.lograge.custom_options = lambda do |event|
    {
      time: event.time.iso8601,
      level: 'INFO',
      environment: Rails.env
    }
  end
end

# Custom logger for API requests
class ApiLogger
  def self.log_request(controller, action, params = {})
    Rails.logger.info({
      type: 'api_request',
      controller: controller.class.name,
      action: action,
      method: controller.request.method,
      path: controller.request.path,
      params: params.except(:password, :password_confirmation, :password_digest),
      user_id: controller.current_user&.id,
      ip: controller.request.remote_ip,
      user_agent: controller.request.user_agent,
      timestamp: Time.current.iso8601
    }.to_json)
  end

  def self.log_error(error, context = {})
    Rails.logger.error({
      type: 'error',
      error_class: error.class.name,
      error_message: error.message,
      backtrace: error.backtrace&.first(10),
      context: context,
      timestamp: Time.current.iso8601
    }.to_json)
  end

  def self.log_security_event(event_type, details = {})
    Rails.logger.warn({
      type: 'security_event',
      event_type: event_type,
      details: details,
      ip: details[:ip],
      user_id: details[:user_id],
      timestamp: Time.current.iso8601
    }.to_json)
  end
end

