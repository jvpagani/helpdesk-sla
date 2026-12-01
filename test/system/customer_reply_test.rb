require "application_system_test_case"

class CustomerReplyTest < ApplicationSystemTestCase
  def setup
    @customer = users(:customer)
    @agent = users(:agent)
    @ticket = tickets(:on_track)
    @ticket.update_column(:status, "waiting_customer")
  end

  test "a customer reply puts the ticket back in progress for the agent" do
    sign_in @customer
    visit customer_ticket_path(@ticket)
    fill_in "Responder", with: "Segue o print da tela."
    click_on "Enviar comentário"
    within("#comments") { assert_text "Segue o print da tela." }

    using_session(:agent) do
      sign_in @agent
      visit agent_tickets_path

      within("[data-column=in_progress]") { assert_text @ticket.title }
      within("[data-column=waiting_customer]") { assert_no_text @ticket.title }
    end
  end
end
