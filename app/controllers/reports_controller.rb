class ReportsController < ApplicationController
  def show
    authorize current_user, policy_class: ReportPolicy

    @year  = params[:year].presence&.to_i || Date.today.year
    @years = available_years

    query  = CommissionQuery.new(user: current_user, year: @year)
    @rows   = query.rows
    @totals = query.totals
  end

  private

  def available_years
    Sale.joins(:contact)
        .where(
          "sales.user_id = :uid OR contacts.primary_user_id = :uid",
          uid: current_user.id
        )
        .pluck(Arel.sql("DISTINCT EXTRACT(YEAR FROM sold_on)::int"))
        .sort
        .presence || [Date.today.year]
  end
end
