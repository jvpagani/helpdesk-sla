class Customer::TicketsController < Customer::BaseController
  include VisibleTicket

  before_action :set_ticket, :set_conversation, only: :show

  def index
    @tab = current_tab
    @tickets = (@tab == "resolved" ? visible_tickets.resolved : visible_tickets.active).order(:sla_due_at)
  end

  def show
  end

  def new
    @ticket = Ticket.new(priority: :medium)
  end

  def create
    @ticket = Ticket.new(ticket_params.merge(customer: current_user))

    if @ticket.save
      redirect_to customer_ticket_path(@ticket), notice: t(".notice")
    else
      render :new, status: :unprocessable_content
    end
  end

  private
    def current_tab
      params[:tab] == "resolved" ? "resolved" : "active"
    end

    def ticket_params
      params.expect(ticket: %i[title description priority])
    end
end
