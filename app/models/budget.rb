class Budget < ApplicationRecord
  belongs_to :user
  belongs_to :contact

  validates :year,   presence: true, numericality: { only_integer: true, greater_than: 2000 }
  validates :amount, presence: true, numericality: { greater_than: 0 }
  validates :user_id, uniqueness: { scope: [:contact_id, :year], message: "already has a budget for this contact and year" }

  scope :for_year, ->(year) { where(year: year) }
  scope :ordered,  -> { order(:year) }
end
