class Comment < ApplicationRecord
  belongs_to :ticket, touch: true
  belongs_to :author, class_name: "User"

  validates :body, presence: true
end
