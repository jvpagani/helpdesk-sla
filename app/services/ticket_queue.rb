class TicketQueue
  PAGE_SIZE = 20
  RESOLVED_LIMIT = 10

  def initialize(tickets, status: nil, priority: nil, breached: nil, agent: nil)
    @tickets = tickets
    @agent = agent
    @status = status
    @priority = priority
    @breached = breached
  end

  def columns
    statuses.index_with { |status| page(status) }
  end

  def page(status, number = 1)
    size = page_size(status)
    ordered(status).offset((number - 1) * size).limit(size)
  end

  def total(status)
    filtered.where(status: status).count
  end

  def next_page(status, number)
    number + 1 if total(status) > number * page_size(status)
  end

  private
    def ordered(status)
      tickets = filtered.where(status: status)
      status == "resolved" ? tickets.order(resolved_at: :desc, id: :desc) : tickets.order(:sla_due_at, :id)
    end

    def page_size(status)
      status == "resolved" ? RESOLVED_LIMIT : PAGE_SIZE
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
