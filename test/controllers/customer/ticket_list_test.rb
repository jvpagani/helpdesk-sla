require "test_helper"

class Customer::TicketListTest < ActionDispatch::IntegrationTest
  def setup
    @customer = users(:customer)
    @other_customer = users(:other_customer)
    @breached = tickets(:breached)
    @on_track = tickets(:on_track)
    @resolved = tickets(:resolved_late)
    @other_ticket = tickets(:other_customer)
  end

  test "a customer sees only their own tickets" do
    sign_in @customer

    get customer_tickets_path

    assert_dom "#tickets", text: /#{@breached.title}/
    assert_dom "#tickets", text: /#{@other_ticket.title}/, count: 0
  end

  test "the active tab lists active tickets by sla due time" do
    sign_in @customer

    get customer_tickets_path

    assert_dom "#tickets > li", 2
    assert_dom "#tickets > li:first-child", text: /#{@breached.title}/
    assert_dom "#tickets > li:last-child", text: /#{@on_track.title}/
  end

  test "the resolved tab lists only resolved tickets" do
    sign_in @customer

    get customer_tickets_path(tab: "resolved")

    assert_dom "#tickets > li", 1
    assert_dom "#tickets", text: /#{@resolved.title}/
  end

  test "each row shows status, priority, sla and last activity, and links to the ticket" do
    sign_in @customer

    get customer_tickets_path

    assert_dom "#tickets > li:first-child" do
      assert_dom "a[href=?]", customer_ticket_path(@breached)
      assert_dom "span", text: "Aberto"
      assert_dom "span", text: "Alta"
      assert_dom "[data-sla-state=breached]"
      assert_dom "time", text: /há/
    end
  end

  test "an empty tab shows a button to open a ticket" do
    sign_in @other_customer

    get customer_tickets_path(tab: "resolved")

    assert_dom "#tickets", count: 0
    assert_dom "a[href=?]", new_customer_ticket_path, text: "Abrir ticket"
  end
end
