class SlaBadgeComponentPreview < ViewComponent::Preview
  def on_track
    render SlaBadgeComponent.new(ticket: Ticket.new(priority: :medium, sla_due_at: 20.hours.from_now))
  end

  def at_risk
    render SlaBadgeComponent.new(ticket: Ticket.new(priority: :medium, sla_due_at: 3.hours.from_now))
  end

  def breached
    render SlaBadgeComponent.new(ticket: Ticket.new(priority: :medium, sla_due_at: 72.minutes.ago))
  end

  def met
    render SlaBadgeComponent.new(ticket: Ticket.new(priority: :medium, sla_due_at: 1.day.ago, resolved_at: 2.days.ago))
  end

  def missed
    render SlaBadgeComponent.new(ticket: Ticket.new(priority: :medium, sla_due_at: 2.days.ago, resolved_at: 1.day.ago))
  end
end
