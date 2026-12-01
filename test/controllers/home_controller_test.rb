require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "sends a customer to their tickets" do
    sign_in users(:customer)

    get root_path

    assert_redirected_to customer_tickets_path
  end

  test "sends an agent to the queue" do
    sign_in users(:agent)

    get root_path

    assert_redirected_to agent_tickets_path
  end

  test "sends a visitor to the login" do
    get root_path

    assert_redirected_to new_user_session_path
  end
end
