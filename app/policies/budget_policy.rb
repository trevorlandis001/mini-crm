class BudgetPolicy < ApplicationPolicy
  def index?  = true
  def show?   = true
  def new?    = owner?
  def create? = true

  def edit?    = owner?
  def update?  = owner?
  def destroy? = owner?

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.where(user: user)
    end
  end

  private

  def owner?
    record.user_id == user.id || record.user_id.nil?
  end
end
