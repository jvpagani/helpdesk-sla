class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  enum :role, { customer: "customer", agent: "agent" }, default: :customer, validate: true

  validates :name, presence: true

  scope :demo, -> { where("email LIKE ?", "%@helpdesk.test").order(:role, :name) }
end
