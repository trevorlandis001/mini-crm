class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  has_many :owned_contacts, class_name: "Contact", foreign_key: :primary_user_id, dependent: :nullify
  has_many :sales,   dependent: :destroy
  has_many :budgets, dependent: :destroy

  validates :name, presence: true
end
