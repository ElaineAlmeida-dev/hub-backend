#!/usr/bin/env ruby

# Script para verificar o banco de dados
puts "🔍 Verificando banco de dados..."

# Carregar o ambiente Rails
require_relative 'config/environment'

puts "\n📊 Estatísticas do banco:"
puts "Total de usuários: #{User.count}"

puts "\n👥 Lista de usuários:"
User.all.each do |user|
  puts "  - ID: #{user.id} | Nome: #{user.name} | Email: #{user.email} | Role: #{user.role} | Ativo: #{user.active}"
end

puts "\n🔍 Últimos usuários criados:"
User.order(created_at: :desc).limit(5).each do |user|
  puts "  - #{user.name} (#{user.email}) - Criado em: #{user.created_at}"
end

puts "\n✅ Verificação concluída!"









