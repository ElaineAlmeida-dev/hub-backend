#!/usr/bin/env ruby

require 'net/http'
require 'json'
require 'uri'

# Configurações
BASE_URL = 'http://localhost:3000/api/v1'
TEST_EMAIL = "teste.auth.#{Time.now.to_i}@example.com"
TEST_PASSWORD = "123456"

puts "Testando Sistema de Autenticacao"
puts "=" * 50

def make_request(method, endpoint, data = nil, token = nil)
  uri = URI("#{BASE_URL}#{endpoint}")
  http = Net::HTTP.new(uri.host, uri.port)
  
  case method.upcase
  when 'GET'
    request = Net::HTTP::Get.new(uri)
  when 'POST'
    request = Net::HTTP::Post.new(uri)
  when 'PUT'
    request = Net::HTTP::Put.new(uri)
  when 'DELETE'
    request = Net::HTTP::Delete.new(uri)
  end
  
  request['Content-Type'] = 'application/json'
  request['Authorization'] = "Bearer #{token}" if token
  request.body = data.to_json if data
  
  response = http.request(request)
  
  {
    status: response.code.to_i,
    body: response.body.empty? ? nil : JSON.parse(response.body),
    headers: response.to_hash
  }
rescue => e
  {
    status: 0,
    error: e.message,
    body: nil
  }
end

# Teste 1: Registro de usuario
puts "\n1. Testando REGISTRO de usuario..."
puts "Email: #{TEST_EMAIL}"

register_data = {
  name: "Teste Auth",
  email: TEST_EMAIL,
  password: TEST_PASSWORD,
  password_confirmation: TEST_PASSWORD
}

result = make_request('POST', '/auth/register', register_data)
puts "Status: #{result[:status]}"
if result[:body]
  puts "Resposta: #{JSON.pretty_generate(result[:body])}"
  if result[:status] == 200 || result[:status] == 201
    puts "SUCESSO: Registro realizado com sucesso!"
  else
    puts "ERRO: Falha no registro"
  end
else
  puts "ERRO na requisicao: #{result[:error]}"
end

# Teste 2: Login
puts "\n2️⃣ Testando LOGIN..."
login_data = {
  email: TEST_EMAIL,
  password: TEST_PASSWORD
}

result = make_request('POST', '/auth/login', login_data)
puts "Status: #{result[:status]}"
if result[:body]
  puts "Resposta: #{JSON.pretty_generate(result[:body])}"
  if result[:status] == 200
    token = result[:body]['token']
    puts "SUCESSO: Login realizado com sucesso!"
    puts "Token JWT obtido: #{token[0..50]}..." if token
  else
    puts "ERRO: Falha no login"
    token = nil
  end
else
  puts "ERRO na requisicao: #{result[:error]}"
  token = nil
end

# Teste 3: Endpoint protegido (perfil do usuário)
if token
  puts "\n3. Testando endpoint PROTEGIDO (/auth/me)..."
  result = make_request('GET', '/auth/me', nil, token)
  puts "Status: #{result[:status]}"
  if result[:body]
    puts "Resposta: #{JSON.pretty_generate(result[:body])}"
    if result[:status] == 200
      puts "SUCESSO: Token JWT valido - acesso autorizado!"
    else
      puts "ERRO: Token JWT invalido ou expirado"
    end
  else
    puts "ERRO na requisicao: #{result[:error]}"
  end
else
  puts "\n3. Pulando teste de endpoint protegido (sem token)"
end

# Teste 4: Tentativa de acesso sem token
puts "\n4. Testando acesso SEM TOKEN (deve falhar)..."
result = make_request('GET', '/auth/me')
puts "Status: #{result[:status]}"
if result[:body]
  puts "Resposta: #{JSON.pretty_generate(result[:body])}"
  if result[:status] == 401
    puts "SUCESSO: Acesso negado corretamente (sem token)"
  else
    puts "ERRO: Falha de seguranca - acesso permitido sem token"
  end
else
  puts "ERRO na requisicao: #{result[:error]}"
end

# Teste 5: Logout
if token
  puts "\n5. Testando LOGOUT..."
  result = make_request('POST', '/auth/logout', nil, token)
  puts "Status: #{result[:status]}"
  if result[:body]
    puts "Resposta: #{JSON.pretty_generate(result[:body])}"
    if result[:status] == 200
      puts "SUCESSO: Logout realizado com sucesso!"
    else
      puts "ERRO: Falha no logout"
    end
  else
    puts "ERRO na requisicao: #{result[:error]}"
  end
  
  # Teste 6: Tentativa de usar token após logout
  puts "\n6. Testando uso de token APOS LOGOUT (deve falhar)..."
  result = make_request('GET', '/auth/me', nil, token)
  puts "Status: #{result[:status]}"
  if result[:body]
    puts "Resposta: #{JSON.pretty_generate(result[:body])}"
    if result[:status] == 401
      puts "SUCESSO: Token invalidado corretamente apos logout"
    else
      puts "ERRO: Falha de seguranca - token ainda valido apos logout"
    end
  else
    puts "ERRO na requisicao: #{result[:error]}"
  end
else
  puts "\n5. Pulando teste de logout (sem token)"
end

puts "\n" + "=" * 50
puts "Testes de autenticacao concluidos!"
