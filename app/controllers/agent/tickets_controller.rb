class Agent::TicketsController < Agent::BaseController
  include VisibleTicket

  before_action :set_ticket, :set_conversation, only: :show

  def index
    @filters = params.permit(:status, :priority, :breached)
    @columns = TicketQueue.new(visible_tickets, **@filters.to_h.symbolize_keys).columns
  end

  def show; end
end
