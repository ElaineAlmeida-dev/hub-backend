# Configuração adicional de CORS para resolver problemas de integração
Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins '*' # Permitir todas as origens em desenvolvimento
    
    resource '*',
      headers: :any,
      methods: [:get, :post, :put, :patch, :delete, :options, :head],
      credentials: false,
      expose: ['Authorization', 'X-Total-Count', 'X-Page-Count']
  end
end


