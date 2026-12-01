class Agent::TicketsController < Agent::BaseController
  include VisibleTicket

  before_action :set_ticket, :set_conversation, only: :show

  def index
    @filters = params.permit(:status, :priority, :breached)
    @mine = params[:agent] == "me"
    @columns = TicketQueue.new(visible_tickets, **@filters.to_h.symbolize_keys, agent: (current_user if @mine)).columns
  end

  def show; end
end
