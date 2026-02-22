class SalePolicy < ApplicationPolicy
  def index?  = true
  def show?   = true
  def new?    = true
  def create? = true

  def edit?    = owner?
  def update?  = owner?
  def destroy? = owner?

  class Scope < ApplicationPolicy::Scope
    def resolve
      scope.all
    end
  end

  private

  def owner?
    record.user == user
  end
end
