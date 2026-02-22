class ReportPolicy < ApplicationPolicy
  # Only the current user can view their own report.
  # The "record" here is the user whose report is being shown.
  def show? = record == user

  class Scope < ApplicationPolicy::Scope
    def resolve = scope
  end
end
