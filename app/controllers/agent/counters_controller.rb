class Agent::CountersController < Agent::BaseController
  include VisibleTicket

  def show
    @kind = params[:id]
    raise ActionController::RoutingError, "Unknown counter" unless DashboardCounters.kind?(@kind)

    counters = DashboardCounters.new(visible_tickets)
    @count = counters.count(@kind)
    @filters = counters.filters(@kind)
  end
end
