class Agent::TicketsController < Agent::BaseController
  include VisibleTicket

  before_action :set_ticket, :set_conversation, only: :show

  def index
  end

  def show
  end
end
