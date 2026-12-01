class Agent::CountersController < Agent::BaseController
  include VisibleTicket

  KINDS = {
    "open" => { scope: :open, filters: { status: "open" } },
    "in_progress" => { scope: :in_progress, filters: { status: "in_progress" } },
    "waiting_customer" => { scope: :waiting_customer, filters: { status: "waiting_customer" } },
    "breached" => { scope: :sla_breached, filters: { breached: "1" } }
  }.freeze

  def show
    @kind = params[:id]
    counter = KINDS.fetch(@kind) { raise ActionController::RoutingError, "Unknown counter" }
    @count = visible_tickets.public_send(counter[:scope]).count
    @filters = counter[:filters]
  end
end
