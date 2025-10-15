class Api::V1::UsersController < Api::V1::BaseController
  skip_before_action :authenticate_user!, only: [:list_public]
  before_action :set_user, only: %i[ show update destroy ]
  before_action :require_admin, only: [:index, :destroy]

  # GET /api/v1/users/list_public - Lista usuários sem autenticação (apenas para visualização)
  def list_public
    users = User.all.order(:created_at)
    
    render json: {
      message: 'Lista de usuários cadastrados',
      total: users.count,
      data: users.map do |user|
        {
          id: user.id,
          name: user.name,
          email: user.email,
          role: user.role,
          active: user.active,
          created_at: user.created_at,
          updated_at: user.updated_at,
          last_login_at: user.last_login_at,
          phone: user.phone,
          cpf: user.cpf
        }
      end
    }
  end

  # GET /api/v1/users
  def index
    users = User.includes(:profile)
                .by_role(params[:role]) if params[:role].present?
    users ||= User.all
    users = users.active unless current_user.admin?
    
    render_paginated_collection(users.recent, UserSerializer)
  end

  # GET /api/v1/users/:id
  def show
    authorize_resource(@user, :show)
    render_resource(@user, UserSerializer)
  end

  # POST /api/v1/users
  def create
    @user = User.new(user_params)
    authorize_resource(@user, :create)

    if @user.save
      render_resource(@user, UserSerializer, :created)
    else
      render_error('User creation failed', @user.errors.full_messages, :unprocessable_entity)
    end
  end

  # PATCH/PUT /api/v1/users/:id
  def update
    authorize_resource(@user, :update)
    
    if @user.update(user_params)
      render_resource(@user, UserSerializer)
    else
      render_error('User update failed', @user.errors.full_messages, :unprocessable_entity)
    end
  end

  # DELETE /api/v1/users/:id
  def destroy
    authorize_resource(@user, :destroy)
    
    if @user.destroy
      render_success({}, message: 'User deleted successfully')
    else
      render_error('User deletion failed', @user.errors.full_messages, :unprocessable_entity)
    end
  end

  # PUT /api/v1/users/:id/activate
  def activate
    @user = User.find(params[:id])
    authorize_resource(@user, :activate)
    
    @user.update(active: true)
    render_resource(@user, UserSerializer, :ok, message: 'User activated successfully')
  end

  # PUT /api/v1/users/:id/deactivate
  def deactivate
    @user = User.find(params[:id])
    authorize_resource(@user, :deactivate)
    
    @user.update(active: false)
    render_resource(@user, UserSerializer, :ok, message: 'User deactivated successfully')
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(
      :name, :email, :password, :password_confirmation, 
      :first_name, :last_name, :role, :active
    ).tap do |permitted|
      # Remove campos restritos para usuários não-admin
      unless current_user&.admin?
        permitted.delete(:role)
        permitted.delete(:active)
      end
    end
  end
end