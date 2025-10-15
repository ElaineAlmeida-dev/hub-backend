class User < ApplicationRecord
  has_secure_password

  # Validations
  validates :name, presence: true, length: { minimum: 2, maximum: 100 }
  validates :email, presence: true, uniqueness: { case_sensitive: false }, 
            format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, presence: true, length: { minimum: 8 }, on: :create
  validates :password_confirmation, presence: true, on: :create

  # Callbacks
  before_save :downcase_email
  before_create :set_default_role

  # Enums
  enum :role, { user: 0, admin: 1, moderator: 2 }

  # Scopes
  scope :active, -> { where(active: true) }
  scope :by_role, ->(role) { where(role: role) }
  scope :recent, -> { order(created_at: :desc) }

  # Instance methods
  def full_name
    "#{first_name} #{last_name}".strip
  end

  def has_role?(role_name)
    role == role_name.to_s
  end

  def admin?
    role == 'admin'
  end

  def moderator?
    role == 'moderator'
  end

  def active?
    active
  end

  def generate_password_reset_token
    update(password_reset_token: SecureRandom.urlsafe_base64, 
           password_reset_sent_at: Time.current)
  end

  def password_reset_token_valid?
    password_reset_sent_at && password_reset_sent_at > 2.hours.ago
  end

  def as_json(options = {})
    super(options.merge(
      except: [:password_digest, :password_reset_token, :password_reset_sent_at],
      methods: [:full_name]
    ))
  end

  private

  def downcase_email
    self.email = email.downcase
  end

  def set_default_role
    self.role ||= 'user'
    self.active ||= true
  end
end
