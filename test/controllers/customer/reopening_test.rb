require "test_helper"

class Customer::ReopeningTest < ActionDispatch::IntegrationTest
  def setup
    @customer = users(:customer)
    @agent = users(:agent)
    @resolved = tickets(:resolved_late)
    @active = tickets(:on_track)
    sign_in @customer
  end

  test "a customer reopens their resolved ticket" do
    post customer_ticket_reopening_path(@resolved)

    @resolved.reload
    assert @resolved.in_progress?
    assert_nil @resolved.resolved_at
    assert_equal @agent, @resolved.agent
    assert_redirected_to customer_ticket_path(@resolved)
    follow_redirect!
    assert_dom "#toasts", text: /Ticket reaberto/
  end

  test "a ticket that is not resolved is not reopened" do
    post customer_ticket_reopening_path(@active)

    assert @active.reload.in_progress?
    follow_redirect!
    assert_dom "#toasts", text: /Só tickets resolvidos/
  end

  test "a customer cannot reopen another customer's ticket" do
    post customer_ticket_reopening_path(tickets(:other_customer))

    assert_response :not_found
  end

  test "the reopen button shows only on resolved tickets" do
    get customer_ticket_path(@resolved)
    assert_dom "form[action=?] button", customer_ticket_reopening_path(@resolved), text: "Reabrir ticket"

    get customer_ticket_path(@active)
    assert_dom "form[action=?]", customer_ticket_reopening_path(@active), count: 0
  end
end
