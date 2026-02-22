class Sale < ApplicationRecord
  belongs_to :contact
  belongs_to :user

  validates :amount,  presence: true, numericality: { greater_than: 0 }
  validates :sold_on, presence: true

  scope :ordered, -> { order(sold_on: :desc) }
  scope :for_year, ->(year) { where(sold_on: Date.new(year).beginning_of_year..Date.new(year).end_of_year) }
end
