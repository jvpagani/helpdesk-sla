require "test_helper"

class Customer::TicketCreationTest < ActionDispatch::IntegrationTest
  def setup
    @customer = users(:customer)
    @params = { ticket: { title: "Cobrança duplicada", description: "Apareceram duas cobranças na fatura.", priority: "high" } }
    sign_in @customer
  end

  test "the form shows the sla hours of each priority" do
    get new_customer_ticket_path

    assert_response :success
    assert_dom "label", text: /Urgente.*4h/m
    assert_dom "label", text: /Baixa.*72h/m
  end

  test "creating a ticket records the sla due time and the signed in customer" do
    freeze_time do
      assert_difference -> { Ticket.count } do
        post customer_tickets_path, params: @params
      end

      ticket = Ticket.last
      assert_equal @customer, ticket.customer
      assert_equal 8.hours.from_now, ticket.sla_due_at
      assert_redirected_to customer_ticket_path(ticket)
    end
    follow_redirect!
    assert_dom "#toasts", text: /Ticket aberto/
  end

  test "an invalid ticket is not saved and shows the errors" do
    @params[:ticket][:title] = ""

    assert_no_difference -> { Ticket.count } do
      post customer_tickets_path, params: @params
    end
    assert_response :unprocessable_content
    assert_dom ".ticket_title", text: /não pode ficar em branco/
  end
end
