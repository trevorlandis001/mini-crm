# frozen_string_literal: true

class StatCardComponent < ApplicationComponent
  def initialize(label:, value:, color: "primary", icon: nil)
    @label = label
    @value = value
    @color = color
    @icon  = icon
  end

  private

  attr_reader :label, :value, :color, :icon
end
