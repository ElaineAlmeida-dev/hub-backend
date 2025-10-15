class UserPolicy < ApplicationPolicy
  def index?
    user.present? && (user.admin? || user.moderator?)
  end

  def show?
    user.present? && (user.admin? || user.moderator? || owner?)
  end

  def create?
    user.present? && (user.admin? || user.moderator?)
  end

  def update?
    user.present? && (user.admin? || (owner? && !role_changed?))
  end

  def destroy?
    user.present? && user.admin? && !owner?
  end

  def activate?
    user.present? && user.admin?
  end

  def deactivate?
    user.present? && user.admin? && !owner?
  end

  def promote?
    user.present? && user.admin? && !owner?
  end

  def demote?
    user.present? && user.admin? && !owner?
  end

  def search?
    user.present? && (user.admin? || user.moderator?)
  end

  def stats?
    user.present? && user.admin?
  end

  class Scope < Scope
    def resolve
      if user.admin?
        scope.all
      elsif user.moderator?
        scope.active
      else
        scope.where(id: user.id)
      end
    end
  end

  private

  def owner?
    record.id == user.id
  end

  def role_changed?
    # Check if the role is being changed in the update
    user_params = user.try(:params) || {}
    user_params.dig(:user, :role).present? && 
    user_params.dig(:user, :role) != record.role
  end
end

