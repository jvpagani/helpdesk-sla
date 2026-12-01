require "test_helper"

class Agent::TicketsControllerTest < ActionDispatch::IntegrationTest
  test "a customer is sent back to the root" do
    sign_in users(:customer)

    get agent_tickets_path

    assert_redirected_to root_path
  end

  test "an agent sees the queue" do
    sign_in users(:agent)

    get agent_tickets_path

    assert_response :success
  end
end
