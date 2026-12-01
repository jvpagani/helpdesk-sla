class Comment < ApplicationRecord
  belongs_to :ticket, touch: true
  belongs_to :author, class_name: "User"

  validates :body, presence: true

  after_create :resume_ticket, if: -> { author.customer? && ticket.waiting_customer? }

  private
    def resume_ticket
      ticket.update!(status: :in_progress)
    end
end
