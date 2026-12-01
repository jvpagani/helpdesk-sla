require "application_system_test_case"

class CustomerTicketDetailTest < ApplicationSystemTestCase
  def setup
    @customer = users(:customer)
    @ticket = tickets(:breached)
  end

  test "a customer comments and the comment shows up without reloading the page" do
    sign_in @customer
    visit customer_ticket_path(@ticket)
    execute_script "window.notReloaded = true"

    fill_in "Responder", with: "A versão do app é a 3.2.1."
    click_on "Enviar comentário"

    within("#comments") { assert_text "A versão do app é a 3.2.1." }
    assert_text "Comentário enviado."
    assert_field "Responder", with: ""
    assert evaluate_script("window.notReloaded")
  end
end
