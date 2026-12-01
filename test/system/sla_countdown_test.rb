require "application_system_test_case"

class SlaCountdownTest < ApplicationSystemTestCase
  def setup
    @customer = users(:customer)
    @ticket = tickets(:on_track)
  end

  test "the sla badge updates by itself" do
    sign_in @customer
    visit customer_tickets_path
    within("#sla_ticket_#{@ticket.id}") { assert_text "vence em" }

    @ticket.update_column(:sla_due_at, 2.minutes.ago)
    execute_script "document.querySelector('[data-controller~=sla-countdown]').dataset.slaCountdownIntervalValue = '200'"

    assert_selector "#sla_ticket_#{@ticket.id}[data-sla-state=breached]", text: "estourou há 2min"
  end
end
