class ContactPolicy < ApplicationPolicy
  # All authenticated users can browse and view contacts
  def index?  = true
  def show?   = true
  def new?    = true
  def create? = true

  # Only the primary user can modify their contacts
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
    record.primary_user == user
  end
end
