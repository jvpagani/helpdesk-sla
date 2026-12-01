require "test_helper"

class Agent::LoadMoreTest < ActionDispatch::IntegrationTest
  def setup
    @agent = users(:agent)
    @customer = users(:customer)
    22.times { |i| Ticket.create!(title: "Aberto #{i}", description: "Aberto.", priority: :low, customer: @customer) }
    sign_in @agent
  end

  test "a column with more tickets than a page ends with a lazy frame for the next page" do
    get agent_tickets_path

    assert_dom "[data-column=open] [data-ticket-title]", 20
    assert_dom "[data-column=open] h2", text: /24/
    assert_dom "[data-column=open] turbo-frame#column_open_page_2[loading=lazy][src=?]", agent_column_path("open", page: 2)
  end

  test "the next page keeps the filters" do
    get agent_tickets_path(priority: "low")

    assert_dom "turbo-frame#column_open_page_2[src=?]", agent_column_path("open", page: 2, priority: "low")
  end

  test "the column endpoint renders the requested page" do
    get agent_column_path("open", page: 2)

    assert_response :success
    assert_dom "turbo-frame#column_open_page_2" do
      assert_dom "[data-ticket-title]", 4
      assert_dom "turbo-frame[loading=lazy]", count: 0
    end
  end

  test "an unknown column is not found" do
    get agent_column_path("nope")

    assert_response :not_found
  end

  test "my tickets keeps only my tickets on the next pages" do
    other_agent = users(:other_agent)
    21.times do |i|
      Ticket.create!(title: "Meu #{i}", description: "Meu.", priority: :low, customer: @customer).update_columns(status: "in_progress", agent_id: @agent.id)
    end
    Ticket.create!(title: "De outro agent", description: "Outro.", priority: :low, customer: @customer).update_columns(status: "in_progress", agent_id: other_agent.id)

    get agent_tickets_path(agent: "me")
    assert_dom "turbo-frame#column_in_progress_page_2[src=?]", agent_column_path("in_progress", page: 2, agent: "me")

    get agent_column_path("in_progress", page: 2, agent: "me")
    assert_dom "[data-ticket-title]", 2
    assert_dom "[data-ticket-title]", text: "De outro agent", count: 0
  end
end
