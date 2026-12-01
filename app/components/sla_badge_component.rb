class SlaBadgeComponent < ViewComponent::Base
  COLORS = {
    on_track: "text-sla-ok",
    at_risk: "bg-sla-risk-bg text-sla-risk font-semibold",
    breached: "bg-sla-late-bg text-sla-late font-semibold",
    met: "text-sla-met",
    missed: "text-sla-missed"
  }.freeze

  def initialize(ticket:)
    @ticket = ticket
  end

  def state
    @ticket.sla_state
  end

  def color
    COLORS.fetch(state)
  end
end
