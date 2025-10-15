class UserSerializer
  include JSONAPI::Serializer

  attributes :id, :name, :email, :first_name, :last_name, :role, :active, 
             :created_at, :updated_at, :last_login_at

  attribute :full_name do |user|
    user.full_name
  end

  # Hide sensitive fields
  attribute :email do |user|
    user.email
  end

  # Add computed attributes
  attribute :is_admin do |user|
    user.admin?
  end

  attribute :is_active do |user|
    user.active?
  end

  # Relationships
  has_many :posts, if: proc { |record, params| params && params[:include_posts] }
  has_one :profile, if: proc { |record, params| params && params[:include_profile] }

  # Custom serialization for different contexts
  class << self
    def public_attributes(user)
      {
        id: user.id,
        name: user.name,
        first_name: user.first_name,
        last_name: user.last_name,
        full_name: user.full_name
      }
    end

    def admin_attributes(user)
      {
        id: user.id,
        name: user.name,
        email: user.email,
        first_name: user.first_name,
        last_name: user.last_name,
        full_name: user.full_name,
        role: user.role,
        active: user.active,
        created_at: user.created_at,
        updated_at: user.updated_at,
        last_login_at: user.last_login_at
      }
    end
  end
end

