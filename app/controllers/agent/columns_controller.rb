class Agent::ColumnsController < Agent::BaseController
  include VisibleTicket
  include TicketQueueFilters

  def show
    @status = params[:id]
    raise ActionController::RoutingError, "Unknown column" unless Ticket.statuses.key?(@status)

    @filters = queue_filters.except(:status)
    @page = params.fetch(:page, 1).to_i
    queue = ticket_queue(@filters.merge(status: @status))
    @tickets = queue.page(@status, @page)
    @next_page = queue.next_page(@status, @page)
  end
end
