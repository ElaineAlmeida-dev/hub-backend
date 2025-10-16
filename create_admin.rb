# Script para criar usuário admin
require_relative 'config/environment'

puts "🔧 Criando usuário admin..."

# Criar usuário admin se não existir
admin = User.find_or_create_by(email: 'admin@example.com') do |user|
  user.name = 'Administrador'
  user.first_name = 'Admin'
  user.last_name = 'Sistema'
  user.password = 'admin123456'
  user.password_confirmation = 'admin123456'
  user.role = 'admin'
  user.active = true
end

puts "✅ Usuário admin criado/atualizado:"
puts "   Email: #{admin.email}"
puts "   Nome: #{admin.name}"
puts "   Role: #{admin.role}"
puts "   Ativo: #{admin.active}"

# Criar usuário comum também
user = User.find_or_create_by(email: 'user@example.com') do |u|
  u.name = 'Usuário Comum'
  u.first_name = 'Usuário'
  u.last_name = 'Comum'
  u.password = 'user123456'
  u.password_confirmation = 'user123456'
  u.role = 'user'
  u.active = true
end

puts "✅ Usuário comum criado/atualizado:"
puts "   Email: #{user.email}"
puts "   Nome: #{user.name}"
puts "   Role: #{user.role}"
puts "   Ativo: #{user.active}"

puts "\n🎉 Usuários criados com sucesso!"
puts "📝 Agora você pode fazer login com:"
puts "   Admin: admin@example.com / admin123456"
puts "   User: user@example.com / user123456"

