class Customer::ReopeningsController < Customer::BaseController
  include VisibleTicket

  before_action :set_ticket

  def create
    if @ticket.resolved? && @ticket.update(status: :in_progress)
      redirect_to customer_ticket_path(@ticket), notice: t(".notice")
    else
      redirect_to customer_ticket_path(@ticket), alert: t(".alert")
    end
  end
end
