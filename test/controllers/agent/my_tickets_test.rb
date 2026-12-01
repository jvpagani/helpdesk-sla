require "test_helper"

class Agent::MyTicketsTest < ActionDispatch::IntegrationTest
  def setup
    @agent = users(:agent)
    @mine = tickets(:on_track)
    @unassigned = tickets(:breached)
    sign_in @agent
  end

  test "the navbar links to my tickets" do
    get agent_tickets_path

    assert_dom "nav a[href=?]", agent_tickets_path(agent: "me"), text: "Meus atendimentos"
  end

  test "my tickets is the queue with only the tickets I took" do
    get agent_tickets_path(agent: "me")

    assert_dom "h1", text: "Meus atendimentos"
    assert_dom "#ticket_#{@mine.id}"
    assert_dom "#ticket_#{@unassigned.id}", count: 0
  end

  test "the filters keep showing only my tickets" do
    get agent_tickets_path(agent: "me")

    assert_dom "form input[type=hidden][name=agent][value=me]"
  end
end
