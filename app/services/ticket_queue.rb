class TicketQueue
  RESOLVED_LIMIT = 10

  def initialize(tickets, status: nil, priority: nil, breached: nil, agent: nil)
    @tickets = tickets
    @agent = agent
    @status = status
    @priority = priority
    @breached = breached
  end

  def columns
    statuses.index_with { |status| column(status) }
  end

  private
    def column(status)
      tickets = filtered.where(status: status)
      status == "resolved" ? tickets.order(resolved_at: :desc).limit(RESOLVED_LIMIT) : tickets.order(:sla_due_at)
    end

    def filtered
      tickets = @tickets.includes(:customer, :agent)
      tickets = tickets.where(priority: @priority) if Ticket.priorities.key?(@priority)
      tickets = tickets.sla_breached if @breached == "1"
      tickets = tickets.where(agent: @agent) if @agent
      tickets
    end

    def statuses
      Ticket.statuses.key?(@status) ? [ @status ] : Ticket.statuses.keys
    end
end
