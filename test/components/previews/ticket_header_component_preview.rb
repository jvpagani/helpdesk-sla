class TicketHeaderComponentPreview < ViewComponent::Preview
  def default
    render TicketHeaderComponent.new(ticket: Ticket.new(title: "App não sincroniza pedidos offline", description: "Os pedidos feitos sem internet não sobem quando a conexão volta.", status: :open, priority: :high, sla_due_at: 72.minutes.ago))
  end
end
