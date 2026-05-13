class TagPolicy < ApplicationPolicy
  def create?
    user.present?
  end

  def update?
    user.present? && !record.protected?
  end

  def destroy?
    update?
  end

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.all
    end
  end
end
