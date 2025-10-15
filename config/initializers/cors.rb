# Be sure to restart your server when you modify this file.

# Avoid CORS issues when API is called from the frontend app.
# Handle Cross-Origin Resource Sharing (CORS) in order to accept cross-origin Ajax requests.

# Read more: https://github.com/cyu/rack-cors

Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins Rails.env.production? ? 
      ENV.fetch('ALLOWED_ORIGINS', 'https://yourdomain.com').split(',') : 
      [
        'http://localhost:3000', 'http://localhost:3001', 'http://localhost:3002',
        'http://localhost:3003', 'http://localhost:3004', 'http://localhost:3005',
        'http://localhost:5173', 'http://localhost:5174', 'http://localhost:8080',
        'http://localhost:8081', 'http://localhost:4200', 'http://localhost:4201',
        'http://localhost:19000', 'http://localhost:19001', 'http://localhost:19002', # Expo ports
        'http://localhost:19006', 'http://localhost:19007', 'http://localhost:19008', # Expo web ports
        'http://127.0.0.1:3000', 'http://127.0.0.1:3001', 'http://127.0.0.1:5173',
        'http://127.0.0.1:19000', 'http://127.0.0.1:19001', 'http://127.0.0.1:19002', # Expo ports
        'http://127.0.0.1:19006', 'http://127.0.0.1:19007', 'http://127.0.0.1:19008', # Expo web ports
        'file://', 'null' # Para arquivos HTML locais
      ]

    resource '*',
      headers: :any,
      methods: [:get, :post, :put, :patch, :delete, :options, :head],
      credentials: true,
      expose: ['Authorization', 'X-Total-Count', 'X-Page-Count']
  end
end
