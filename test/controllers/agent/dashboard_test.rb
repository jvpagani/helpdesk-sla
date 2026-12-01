require "test_helper"

class Agent::DashboardTest < ActionDispatch::IntegrationTest
  def setup
    @agent = users(:agent)
    @customer = users(:customer)
  end

  test "the dashboard loads each counter in a lazy frame" do
    sign_in @agent

    get agent_root_path

    assert_response :success
    %w[open in_progress waiting_customer breached].each do |kind|
      assert_dom "turbo-frame#counter_#{kind}[loading=lazy][src=?]", agent_counter_path(kind)
    end
  end

  test "a counter shows how many tickets there are and links to the filtered queue" do
    sign_in @agent

    get agent_counter_path("open")

    assert_dom "turbo-frame#counter_open" do
      assert_dom "a[href=?]", agent_tickets_path(status: "open"), text: /#{Ticket.open.count}/
    end
  end

  test "the breached counter counts the active tickets past their due time" do
    sign_in @agent

    get agent_counter_path("breached")

    assert_dom "turbo-frame#counter_breached a[href=?]", agent_tickets_path(breached: "1"), text: /#{Ticket.sla_breached.count}/
  end

  test "the navbar links to the dashboard" do
    sign_in @agent

    get agent_tickets_path

    assert_dom "nav a[href=?]", agent_root_path, text: "Painel"
  end

  test "a customer cannot open the dashboard" do
    sign_in @customer

    get agent_root_path

    assert_redirected_to root_path
  end
end
