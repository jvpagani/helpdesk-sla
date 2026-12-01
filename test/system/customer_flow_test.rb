require "application_system_test_case"

class CustomerFlowTest < ApplicationSystemTestCase
  test "a customer signs up, opens a ticket and comments on it" do
    visit new_user_registration_path
    fill_in "Nome", with: "Ana Souza"
    fill_in "E-mail", with: "ana@example.com"
    fill_in "Senha", with: "secret123"
    fill_in "Confirmação da senha", with: "secret123"
    click_on "Criar conta"
    assert_text "Nenhum ticket ativo"

    click_on "Abrir ticket", match: :first
    fill_in "Assunto", with: "Cobrança duplicada no cartão"
    fill_in "Descrição", with: "Apareceram duas cobranças iguais na fatura."
    find("label", text: "Urgente").click
    click_on "Abrir ticket"

    assert_text "Ticket aberto."
    assert_selector "h1", text: "Cobrança duplicada no cartão"
    assert_text "Urgente"
    assert_text "vence em 3h"

    execute_script "window.notReloaded = true"
    fill_in "Responder", with: "O valor é de R$ 89,90."
    click_on "Enviar comentário"

    within("#comments") { assert_text "O valor é de R$ 89,90." }
    assert evaluate_script("window.notReloaded")
  end
end
