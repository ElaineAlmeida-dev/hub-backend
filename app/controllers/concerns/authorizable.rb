module Authorizable
  extend ActiveSupport::Concern

  private

  def authorize_resource(resource, action = nil)
    action ||= action_name.to_sym
    # Implementação simples de autorização sem Pundit
    case action
    when :show, :update, :destroy
      unless current_user&.admin? || resource.id == current_user&.id
        render json: { 
          error: 'Forbidden', 
          message: 'You are not authorized to perform this action' 
        }, status: :forbidden
      end
    when :index
      unless current_user&.admin? || current_user&.moderator?
        render json: { 
          error: 'Forbidden', 
          message: 'You are not authorized to perform this action' 
        }, status: :forbidden
      end
    end
  end

  def handle_authorization_error(exception)
    render json: { 
      error: 'Forbidden', 
      message: 'You are not authorized to perform this action' 
    }, status: :forbidden
  end

  def require_role(required_role)
    unless current_user&.has_role?(required_role)
      render json: { 
        error: 'Forbidden', 
        message: "Required role: #{required_role}" 
      }, status: :forbidden
    end
  end

  def require_admin
    require_role(:admin)
  end
end
