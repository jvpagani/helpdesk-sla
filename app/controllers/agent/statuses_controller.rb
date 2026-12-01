class Agent::StatusesController < Agent::BaseController
  include VisibleTicket

  before_action :set_ticket

  def update
    from = @ticket.status

    if @ticket.update(status: params[:status])
      respond_to do |format|
        format.turbo_stream
        format.html { redirect_to agent_ticket_path(@ticket), notice: t(".notice", status: t("tickets.statuses.#{@ticket.status}")) }
      end
    else
      message = t(".alert", from: t("tickets.statuses.#{from}"), to: t("tickets.statuses.#{params[:status]}", default: params[:status].to_s))
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.append("toasts", ToastComponent.new(message: message, kind: "alert")), status: :unprocessable_content }
        format.html { redirect_to agent_ticket_path(@ticket), alert: message }
      end
    end
  end
end
