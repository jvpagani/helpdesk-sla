require "test_helper"

class Agent::TicketsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @customer = users(:customer)
    @agent = users(:agent)
  end

  test "a customer is sent back to the root" do
    sign_in @customer

    get agent_tickets_path

    assert_redirected_to root_path
  end

  test "an agent sees the queue" do
    sign_in @agent

    get agent_tickets_path

    assert_response :success
  end
end
