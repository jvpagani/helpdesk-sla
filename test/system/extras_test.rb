require "application_system_test_case"

class ExtrasTest < ApplicationSystemTestCase
  def setup
    @agent = users(:agent)
    @customer = users(:customer)
    @resolved = tickets(:resolved_late)
  end

  test "the agent dashboard loads the counters and links to the queue" do
    sign_in @agent
    visit agent_root_path

    within("turbo-frame#counter_breached") { assert_text "SLA estourado" }
    within("turbo-frame#counter_open") { assert_text Ticket.open.count.to_s }

    within("turbo-frame#counter_breached") { click_on "SLA estourado" }
    assert_current_path agent_tickets_path(breached: "1")
  end

  test "a customer reopens a resolved ticket" do
    sign_in @customer
    visit customer_ticket_path(@resolved)

    click_on "Reabrir ticket"

    assert_text "Ticket reaberto."
    within("header") { assert_text "Em atendimento" }
    assert_no_button "Reabrir ticket"
  end
end
