require "application_system_test_case"

class AgentQueueTest < ApplicationSystemTestCase
  def setup
    @agent = users(:agent)
    @breached = tickets(:breached)
    @other = tickets(:other_customer)
  end

  test "filters go to the url and the back button restores them" do
    sign_in @agent
    visit agent_tickets_path

    select "Aberto", from: "Status"
    click_on "Filtrar"
    assert_current_path "/agent/tickets?status=open&priority="

    check "SLA vencido"
    click_on "Filtrar"
    assert_current_path "/agent/tickets?status=open&priority=&breached=1"
    assert_no_text @other.title

    go_back

    assert_current_path "/agent/tickets?status=open&priority="
    assert_text @other.title
    assert_select "Status", selected: "Aberto"
    assert_no_checked_field "SLA vencido"
  end
end
