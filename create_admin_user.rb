require_relative 'config/environment'

puts "🔧 Criando usuário admin..."

# Verificar se já existe
if User.exists?(email: 'admin@example.com')
  puts "❌ Admin já existe!"
  admin = User.find_by(email: 'admin@example.com')
else
  # Criar admin
  admin = User.create!(
    email: 'admin@example.com',
    name: 'Administrador',
    first_name: 'Admin',
    last_name: 'Sistema',
    password: 'admin123456',
    password_confirmation: 'admin123456',
    role: 'admin',
    active: true
  )
  puts "✅ Admin criado!"
end

puts "📝 Dados do admin:"
puts "   Email: #{admin.email}"
puts "   Nome: #{admin.name}"
puts "   Role: #{admin.role}"
puts "   Ativo: #{admin.active}"

# Testar login
puts "\n🧪 Testando login..."
if admin.authenticate('admin123456')
  puts "✅ Senha válida!"
else
  puts "❌ Senha inválida!"
end

puts "\n🎉 Admin pronto para uso!"
puts "📝 Use: admin@example.com / admin123456"

