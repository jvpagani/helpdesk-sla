class Agent::AssignmentsController < Agent::BaseController
  include VisibleTicket

  before_action :set_ticket

  def create
    @ticket.assign!(current_user)

    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to agent_ticket_path(@ticket), notice: t(".notice") }
    end
  end
end
