class Agent::DashboardsController < Agent::BaseController
  def show
    @kinds = Agent::CountersController::KINDS.keys
  end
end
