class Agent::StatusesController < Agent::BaseController
  include VisibleTicket

  before_action :set_ticket

  def update
    from = @ticket.status

    if @ticket.move_to(params[:status], agent: current_user)
      notice = t(".notice", status: Ticket.human_status(@ticket.status))
      respond_to do |format|
        format.turbo_stream do
          if params[:source] == "queue"
            flash[:notice] = notice
            render turbo_stream: turbo_stream.refresh(request_id: nil)
          end
        end
        format.html { redirect_to agent_ticket_path(@ticket), notice: notice }
      end
    else
      message = t(".alert", from: Ticket.human_status(from), to: Ticket.human_status(params[:status]))
      respond_to do |format|
        format.turbo_stream { render turbo_stream: turbo_stream.append("toasts", ToastComponent.new(message: message, kind: "alert")), status: :unprocessable_content }
        format.html { redirect_to agent_ticket_path(@ticket), alert: message }
      end
    end
  end
end
