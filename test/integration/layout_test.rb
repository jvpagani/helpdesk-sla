require "test_helper"

class LayoutTest < ActionDispatch::IntegrationTest
  def setup
    @customer = users(:customer)
    @agent = users(:agent)
  end

  test "a customer gets the customer navbar" do
    sign_in @customer

    get customer_tickets_path

    assert_dom "nav a[href=?]", customer_tickets_path, text: "Meus tickets"
    assert_dom "nav a[href=?]", agent_tickets_path, count: 0
    assert_dom "nav", text: /Marina Alves/
  end

  test "an agent gets the agent navbar" do
    sign_in @agent

    get agent_tickets_path

    assert_dom "nav a[href=?]", agent_tickets_path, text: "Fila"
    assert_dom "nav a[href=?]", customer_tickets_path, count: 0
  end

  test "a visitor gets no navbar" do
    get new_user_session_path

    assert_dom "nav", count: 0
  end

  test "flash messages go to a live region" do
    post user_session_path, params: { user: { email: @customer.email, password: "wrong" } }

    assert_dom "#toasts[aria-live=polite]", text: /E-mail ou senha inválidos./
  end
end
