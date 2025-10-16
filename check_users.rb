require_relative 'config/environment'

puts "👥 Usuários no banco:"
User.all.each do |user|
  puts "  - #{user.email} | #{user.name} | #{user.role} | Ativo: #{user.active}"
end

puts "\n📊 Total: #{User.count} usuários"

