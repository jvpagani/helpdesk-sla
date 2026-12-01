class Agent::TicketsController < Agent::BaseController
  include VisibleTicket
  include TicketQueueFilters

  before_action :set_ticket, :set_conversation, only: :show

  def index
    @filters = queue_filters
    @mine = @filters[:agent] == "me"
    @queue = ticket_queue(@filters)
    @columns = @queue.columns
  end

  def show; end
end
