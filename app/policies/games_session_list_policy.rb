class GamesSessionListPolicy < ApplicationPolicy
  class Scope < Scope
    def resolve
      scope.where(user: user)
    end
  end

  def create?
    user.present?
  end

  # Players can only leave a session they joined themselves.
  def destroy?
    record.user == user
  end
end
