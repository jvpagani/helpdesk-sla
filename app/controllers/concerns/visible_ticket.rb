module VisibleTicket
  extend ActiveSupport::Concern

  private
    def visible_tickets
      Ticket.visible_to(current_user)
    end

    def set_ticket
      @ticket = visible_tickets.find(params[:ticket_id] || params[:id])
    end

    def set_conversation
      @comments = @ticket.comments.includes(:author).order(:created_at)
    end
end
