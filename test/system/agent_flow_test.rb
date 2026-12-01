require "application_system_test_case"

class AgentFlowTest < ApplicationSystemTestCase
  def setup
    @agent = users(:agent)
    @breached = tickets(:breached)
    @other = tickets(:other_customer)
  end

  test "an agent filters breached tickets, takes one, changes its status and comments" do
    sign_in @agent
    visit agent_tickets_path

    check "SLA vencido"
    click_on "Filtrar"
    assert_no_text @other.title
    click_on @breached.title

    within("#ticket_sidebar") { click_on "Assumir" }
    assert_text "Você assumiu o ticket."
    within("#ticket_header") { assert_text "Em atendimento" }
    within("#ticket_sidebar") { assert_text @agent.name }

    execute_script "window.notReloaded = true"
    within("#ticket_sidebar") do
      select "Aguardando cliente", from: "Mudar status"
      click_on "Salvar status"
    end
    assert_text "Status alterado para Aguardando cliente."
    within("#ticket_header") { assert_text "Aguardando cliente" }

    fill_in "Responder", with: "Pode me mandar um print da tela?"
    click_on "Enviar comentário"

    within("#comments") { assert_text "Pode me mandar um print da tela?" }
    assert evaluate_script("window.notReloaded")
  end
end
