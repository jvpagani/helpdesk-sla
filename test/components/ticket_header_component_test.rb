require "test_helper"

class TicketHeaderComponentTest < ViewComponent::TestCase
  def setup
    @ticket = tickets(:breached)
  end

  test "shows the title, the badges and the description" do
    render_inline TicketHeaderComponent.new(ticket: @ticket)

    assert_selector "header#ticket_header h1", text: @ticket.title
    assert_selector "header span", text: "Aberto"
    assert_selector "header span", text: "Alta"
    assert_selector "header [data-sla-state=breached]"
    assert_text "Os pedidos feitos sem internet"
  end

  test "shows extra content after the description" do
    render_inline(TicketHeaderComponent.new(ticket: @ticket)) { "Reabrir ticket" }

    assert_selector "header", text: /Reabrir ticket/
  end
end
