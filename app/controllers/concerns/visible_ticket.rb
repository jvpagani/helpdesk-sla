module VisibleTicket
  extend ActiveSupport::Concern

  private
    def set_ticket
      @ticket = Ticket.visible_to(current_user).find(params[:ticket_id] || params[:id])
    end

    def set_conversation
      @comments = @ticket.comments.includes(:author).order(:created_at)
    end
end
