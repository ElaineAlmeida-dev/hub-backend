class Api::V1::HealthController < Api::V1::BaseController
  skip_before_action :authenticate_user!

  # GET 
  def check
    health_status = {
      status: 'ok',
      timestamp: Time.current.iso8601,
      version: Rails.application.class.module_parent_name.downcase,
      environment: Rails.env,
      database: database_status,
      redis: redis_status,
      uptime: uptime
    }

    status_code = health_status[:database] == 'ok' ? :ok : :service_unavailable
    
    render json: health_status, status: status_code
  end

  # GET 
  def detailed
    require_admin_or_monitoring

    detailed_status = {
      status: 'ok',
      timestamp: Time.current.iso8601,
      version: Rails.application.class.module_parent_name.downcase,
      environment: Rails.env,
      ruby_version: RUBY_VERSION,
      rails_version: Rails.version,
      database: database_detailed_status,
      redis: redis_detailed_status,
      memory: memory_status,
      uptime: uptime,
      active_users: active_users_count,
      total_users: User.count,
      recent_errors: recent_errors_count
    }

    status_code = detailed_status[:database][:status] == 'ok' ? :ok : :service_unavailable
    
    render json: detailed_status, status: status_code
  end

  private

  def database_status
    ActiveRecord::Base.connection.execute('SELECT 1')
    'ok'
  rescue => e
    Rails.logger.error "Database health check failed: #{e.message}"
    'error'
  end

  def database_detailed_status
    start_time = Time.current
    ActiveRecord::Base.connection.execute('SELECT 1')
    response_time = ((Time.current - start_time) * 1000).round(2)
    
    {
      status: 'ok',
      response_time_ms: response_time,
      connection_pool: {
        size: ActiveRecord::Base.connection_pool.size,
        checked_out: ActiveRecord::Base.connection_pool.checked_out,
        available: ActiveRecord::Base.connection_pool.available
      }
    }
  rescue => e
    {
      status: 'error',
      error: e.message
    }
  end

  def redis_status
    
    Rails.cache.write('health_check', 'ok', expires_in: 1.minute)
    Rails.cache.read('health_check') == 'ok' ? 'ok' : 'error'
  rescue => e
    Rails.logger.error "Redis health check failed: #{e.message}"
    'error'
  end

  def redis_detailed_status
    start_time = Time.current
    Rails.cache.write('health_check_detailed', 'ok', expires_in: 1.minute)
    value = Rails.cache.read('health_check_detailed')
    response_time = ((Time.current - start_time) * 1000).round(2)
    
    {
      status: value == 'ok' ? 'ok' : 'error',
      response_time_ms: response_time
    }
  rescue => e
    {
      status: 'error',
      error: e.message
    }
  end

  def memory_status
    if RUBY_PLATFORM.include?('linux')
      memory_info = File.read('/proc/meminfo')
      total_match = memory_info.match(/MemTotal:\s+(\d+)\s+kB/)
      available_match = memory_info.match(/MemAvailable:\s+(\d+)\s+kB/)
      
      if total_match && available_match
        total = total_match[1].to_i / 1024 / 1024 # Convert to GB
        available = available_match[1].to_i / 1024 / 1024 # Convert to GB
        used = total - available
        
        {
          total_gb: total.round(2),
          used_gb: used.round(2),
          available_gb: available.round(2),
          usage_percentage: ((used / total) * 100).round(2)
        }
      end
    end
    
    { status: 'unavailable', platform: RUBY_PLATFORM }
  rescue => e
    { status: 'error', error: e.message }
  end

  def uptime
    
    if File.exist?('tmp/restart.txt')
      File.mtime('tmp/restart.txt')
    else
      'unknown'
    end
  end

  def active_users_count
    
    User.where('last_login_at > ?', 24.hours.ago).count
  end

  def recent_errors_count
    # Count of errors in the last hour (this would need to be implemented with proper error tracking)
    0
  end

  def require_admin_or_monitoring
    
    return if current_user&.admin?
    return if request.headers['X-Monitoring-Token'] == Rails.application.credentials.monitoring_token
    
    render json: { error: 'Forbidden' }, status: :forbidden
  end
end

