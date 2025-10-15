class Rack::Attack
  # Configure Redis for caching (if available)
  # Rack::Attack.cache.store = ActiveSupport::Cache::RedisCacheStore.new(url: ENV['REDIS_URL'])

  # Whitelist localhost in development
  if Rails.env.development?
    Rack::Attack.safelist('allow-localhost') do |req|
      '127.0.0.1' == req.ip || '::1' == req.ip
    end
  end

  # Rate limiting for authentication endpoints
  throttle('auth/login', limit: 5, period: 1.minute) do |req|
    if req.path == '/api/v1/auth/login' && req.post?
      req.ip
    end
  end

  throttle('auth/register', limit: 3, period: 1.hour) do |req|
    if req.path == '/api/v1/auth/register' && req.post?
      req.ip
    end
  end

  throttle('auth/forgot-password', limit: 3, period: 1.hour) do |req|
    if req.path == '/api/v1/auth/forgot-password' && req.post?
      req.ip
    end
  end

  # General API rate limiting
  throttle('api/req', limit: 100, period: 1.minute) do |req|
    if req.path.start_with?('/api/')
      req.ip
    end
  end

  # Stricter rate limiting for authenticated users
  throttle('api/authenticated', limit: 300, period: 1.minute) do |req|
    if req.path.start_with?('/api/') && req.env['HTTP_AUTHORIZATION'].present?
      # Use user ID if available, fallback to IP
      user_id = req.env['rack.attack.user_id'] || req.ip
      user_id
    end
  end

  # Block suspicious requests
  blocklist('block-bad-user-agents') do |req|
    # Block requests with suspicious user agents
    bad_user_agents = [
      /curl/i, /wget/i, /python/i, /bot/i, /spider/i, /crawler/i
    ]
    
    bad_user_agents.any? { |pattern| pattern.match?(req.user_agent) }
  end

  # Block requests from known bad IPs (you would populate this from a database)
  # blocklist('block-bad-ips') do |req|
  #   BadIp.exists?(ip_address: req.ip)
  # end

  # Custom response for blocked requests
  self.blocklisted_responder = lambda do |env|
    [
      403,
      { 'Content-Type' => 'application/json' },
      [{ error: 'Forbidden', message: 'Your request has been blocked due to suspicious activity.' }.to_json]
    ]
  end

  # Custom response for rate limited requests
  self.throttled_responder = lambda do |env|
    match_data = env['rack.attack.match_data']
    now = match_data[:epoch_time]
    
    [
      429,
      {
        'Content-Type' => 'application/json',
        'Retry-After' => match_data[:period].to_s
      },
      [{
        error: 'Too Many Requests',
        message: 'Rate limit exceeded. Please try again later.',
        retry_after: match_data[:period]
      }.to_json]
    ]
  end

  # Log blocked requests
  ActiveSupport::Notifications.subscribe('rack.attack') do |name, start, finish, request_id, payload|
    req = payload[:request]
    
    Rails.logger.warn "Rack::Attack #{payload[:match_discriminator]} #{req.ip} #{req.request_method} #{req.fullpath}"
  end
end
