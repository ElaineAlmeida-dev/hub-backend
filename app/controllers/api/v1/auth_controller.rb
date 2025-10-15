class Api::V1::AuthController < Api::V1::BaseController
  skip_before_action :authenticate_user!, only: [:login, :register, :forgot_password, :reset_password]
  before_action :validate_login_params, only: [:login]
  before_action :validate_register_params, only: [:register]

  # POST /api/v1/auth/login
  def login
    user = User.find_by(email: login_params[:email].downcase)
    
    if user&.authenticate(login_params[:password])
      if user.active?
        user.update(last_login_at: Time.current)
        token = generate_jwt_token(user)
        
        render json: {
          message: 'Login successful',
          data: {
            user: user.as_json,
            token: token,
            expires_at: 24.hours.from_now.iso8601
          }
        }
      else
        render json: { error: 'Account is deactivated' }, status: :unauthorized
      end
    else
      render json: { error: 'Invalid email or password' }, status: :unauthorized
    end
  end

  # POST 
  def register
    user = User.new(register_params)
    
    if user.save
      token = generate_jwt_token(user)
      
      render json: {
        message: 'Registration successful',
        data: {
          user: user.as_json,
          token: token,
          expires_at: 24.hours.from_now.iso8601
        }
      }, status: :created
    else
      render json: { 
        error: 'Registration failed', 
        details: user.errors.full_messages 
      }, status: :unprocessable_entity
    end
  end

  # POST /logout
  def logout
    
    Rails.logger.info "User #{current_user.id} logged out"
    render json: { message: 'Logout successful' }
  end

  # POST /forgot-password
  def forgot_password
    user = User.find_by(email: params[:email]&.downcase)
    
    if user
      user.generate_password_reset_token
      
      render json: { message: 'Password reset instructions sent to your email' }
    else
      
      render json: { message: 'If the email exists, reset instructions have been sent' }
    end
  end

  # POST /reset-password
  def reset_password
    user = User.find_by(password_reset_token: params[:token])
    
    if user&.password_reset_token_valid?
      if user.update(password: params[:password], password_confirmation: params[:password_confirmation])
        user.update(password_reset_token: nil, password_reset_sent_at: nil)
        render json: { message: 'Password reset successful' }
      else
        render json: { 
          error: 'Password reset failed', 
          details: user.errors.full_messages 
        }, status: :unprocessable_entity
      end
    else
      render json: { error: 'Invalid or expired reset token' }, status: :unprocessable_entity
    end
  end

  # GET /
  def me
    render json: {
      message: 'User profile retrieved',
      data: current_user.as_json
    }
  end

  # PUT /
  def update_profile
    if current_user.update(profile_params)
      render json: {
        message: 'Profile updated successfully',
        data: current_user.as_json
      }
    else
      render json: { 
        error: 'Profile update failed', 
        details: current_user.errors.full_messages 
      }, status: :unprocessable_entity
    end
  end

  # PUT /change-password
  def change_password
    if current_user.authenticate(change_password_params[:current_password])
      if current_user.update(
        password: change_password_params[:new_password],
        password_confirmation: change_password_params[:new_password_confirmation]
      )
        render json: { message: 'Password changed successfully' }
      else
        render json: { 
          error: 'Password change failed', 
          details: current_user.errors.full_messages 
        }, status: :unprocessable_entity
      end
    else
      render json: { error: 'Current password is incorrect' }, status: :unauthorized
    end
  end

  private

  def login_params
    params.require(:auth).permit(:email, :password)
  end

  def register_params
    params.require(:auth).permit(:name, :email, :password, :password_confirmation, :first_name, :last_name)
  end

  def profile_params
    params.require(:user).permit(:name, :first_name, :last_name)
  end

  def change_password_params
    params.require(:password).permit(:current_password, :new_password, :new_password_confirmation)
  end

  def validate_login_params
    unless login_params[:email].present? && login_params[:password].present?
      render json: { error: 'Email and password are required' }, status: :bad_request
    end
  end

  def validate_register_params
    unless register_params[:email].present? && register_params[:password].present?
      render json: { error: 'Email and password are required' }, status: :bad_request
    end
  end
end
