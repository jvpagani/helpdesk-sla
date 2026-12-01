require "test_helper"

class Customer::TicketsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @customer = users(:customer)
    @agent = users(:agent)
  end

  test "an agent is sent back to the root" do
    sign_in @agent

    get customer_tickets_path

    assert_redirected_to root_path
  end

  test "a customer sees their tickets" do
    sign_in @customer

    get customer_tickets_path

    assert_response :success
  end
end
