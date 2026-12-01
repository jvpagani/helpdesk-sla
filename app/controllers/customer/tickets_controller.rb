class Customer::TicketsController < Customer::BaseController
  include VisibleTicket

  before_action :set_ticket, :set_conversation, only: :show

  def index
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
    def ticket_params
      params.expect(ticket: %i[title description priority])
    end
end
