require "application_system_test_case"

class AutoSubmitTest < ApplicationSystemTestCase
  def setup
    @agent = users(:agent)
    @other = tickets(:other_customer)
  end

  test "the queue filters apply as soon as they change" do
    sign_in @agent
    visit agent_tickets_path

    select "Aberto", from: "Status"
    assert_current_path "/agent/tickets?status=open&priority="

    check "SLA vencido"
    assert_current_path "/agent/tickets?status=open&priority=&breached=1"
    assert_no_text @other.title
  end
end
