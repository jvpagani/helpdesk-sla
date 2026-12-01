module TicketQueueFilters
  extend ActiveSupport::Concern

  private
    def queue_filters
      params.permit(:status, :priority, :breached, :agent).to_h.symbolize_keys
    end

    def ticket_queue(filters)
      TicketQueue.new(visible_tickets, **filters.except(:agent), agent: (current_user if filters[:agent] == "me"))
    end
end
