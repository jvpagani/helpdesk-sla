class TicketHeaderComponent < ViewComponent::Base
  def initialize(ticket:)
    @ticket = ticket
  end
end
