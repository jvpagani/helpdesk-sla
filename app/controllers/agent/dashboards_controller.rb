class Agent::DashboardsController < Agent::BaseController
  def show
    @kinds = DashboardCounters.kinds
  end
end
