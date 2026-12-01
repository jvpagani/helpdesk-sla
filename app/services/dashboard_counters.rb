class DashboardCounters
  KINDS = {
    "open" => { scope: :open, filters: { status: "open" } },
    "in_progress" => { scope: :in_progress, filters: { status: "in_progress" } },
    "waiting_customer" => { scope: :waiting_customer, filters: { status: "waiting_customer" } },
    "breached" => { scope: :sla_breached, filters: { breached: "1" } }
  }.freeze

  def self.kinds
    KINDS.keys
  end

  def self.kind?(kind)
    KINDS.key?(kind)
  end

  def initialize(tickets)
    @tickets = tickets
  end

  def count(kind)
    @tickets.public_send(KINDS.fetch(kind)[:scope]).count
  end

  def filters(kind)
    KINDS.fetch(kind)[:filters]
  end
end
