class TaskEventPolicy < ApplicationPolicy
  def show?
    owner?
  end

  def update?
    owner?
  end

  def status?
    owner?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.where(user:)
    end
  end

  private

  def owner?
    user.present? && record.user_id == user.id
  end
end
