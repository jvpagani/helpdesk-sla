require "test_helper"

class Customer::TicketsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @customer = users(:customer)
    @agent = users(:agent)
    @ticket = tickets(:breached)
    @other_ticket = tickets(:other_customer)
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

  test "a customer opens their ticket and reads the conversation in order" do
    sign_in @customer

    get customer_ticket_path(@ticket)

    assert_response :success
    assert_dom "h1", text: @ticket.title
    assert_dom "#comments > *", 2
    assert_dom "#comments > *:first-child", text: /Já tentei sair e entrar/
    assert_dom "#comments > *:last-child", text: /versão do app/
  end

  test "a customer gets 404 opening another customer's ticket" do
    sign_in @customer

    get customer_ticket_path(@other_ticket)

    assert_response :not_found
  end
end
