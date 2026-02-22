# frozen_string_literal: true

class CommissionTableComponent < ApplicationComponent
  def initialize(rows:, totals:)
    @rows   = rows
    @totals = totals
  end

  private

  attr_reader :rows, :totals

  def quarter_label(q)
    "Q#{q}"
  end
end
