require "test_helper"

class TicketVisibilityTest < ActiveSupport::TestCase
  def setup
    @customer = users(:customer)
    @agent = users(:agent)
    @own_ticket = tickets(:breached)
    @other_ticket = tickets(:other_customer)
  end

  test "a customer sees only their own tickets" do
    visible = Ticket.visible_to(@customer)

    assert_includes visible, @own_ticket
    assert_not_includes visible, @other_ticket
  end

  test "an agent sees every ticket" do
    assert_equal Ticket.count, Ticket.visible_to(@agent).count
  end
end
