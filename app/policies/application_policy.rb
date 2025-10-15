class ApplicationPolicy
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  def index?
    user.present?
  end

  def show?
    user.present?
  end

  def create?
    user.present?
  end

  def new?
    create?
  end

  def update?
    user.present? && (user.admin? || owner?)
  end

  def edit?
    update?
  end

  def destroy?
    user.present? && (user.admin? || owner?)
  end

  def activate?
    user.present? && user.admin?
  end

  def deactivate?
    user.present? && user.admin?
  end

  def promote?
    user.present? && user.admin?
  end

  def demote?
    user.present? && user.admin?
  end

  class Scope
    attr_reader :user, :scope

    def initialize(user, scope)
      @user = user
      @scope = scope
    end

    def resolve
      if user.admin?
        scope.all
      else
        scope.active
      end
    end
  end

  private

  def owner?
    record.respond_to?(:user_id) && record.user_id == user.id
  end

  def admin?
    user.admin?
  end

  def moderator?
    user.moderator? || user.admin?
  end
end

