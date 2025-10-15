# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

puts "🌱 Starting database seeding..."

# Create admin user
admin_user = User.find_or_create_by(email: 'admin@example.com') do |user|
  user.name = 'Admin User'
  user.first_name = 'Admin'
  user.last_name = 'User'
  user.password = 'admin123456'
  user.password_confirmation = 'admin123456'
  user.role = 'admin'
  user.active = true
end

puts "✅ Admin user created: #{admin_user.email}"

# Create regular user
regular_user = User.find_or_create_by(email: 'user@example.com') do |user|
  user.name = 'Regular User'
  user.first_name = 'Regular'
  user.last_name = 'User'
  user.password = 'user123456'
  user.password_confirmation = 'user123456'
  user.role = 'user'
  user.active = true
end

puts "✅ Regular user created: #{regular_user.email}"

# Create moderator user
moderator_user = User.find_or_create_by(email: 'moderator@example.com') do |user|
  user.name = 'Moderator User'
  user.first_name = 'Moderator'
  user.last_name = 'User'
  user.password = 'moderator123456'
  user.password_confirmation = 'moderator123456'
  user.role = 'moderator'
  user.active = true
end

puts "✅ Moderator user created: #{moderator_user.email}"

puts "🎉 Database seeding completed!"
puts "\n📋 Test Users Created:"
puts "  Admin: admin@example.com / admin123456"
puts "  User: user@example.com / user123456"
puts "  Moderator: moderator@example.com / moderator123456"
puts "\n🚀 You can now start the server with: rails server"
puts "📚 API Documentation available at: http://localhost:3000/api-docs"
