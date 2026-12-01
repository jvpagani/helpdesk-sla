require "application_system_test_case"

class AuthenticationTest < ApplicationSystemTestCase
  def setup
    @customer = users(:customer)
    @agent = users(:agent)
  end

  test "a visitor signs up and lands on their tickets" do
    visit new_user_registration_path

    fill_in "Nome", with: "Ana Souza"
    fill_in "E-mail", with: "ana@example.com"
    fill_in "Senha", with: "secret123"
    fill_in "Confirmação da senha", with: "secret123"
    click_on "Criar conta"

    assert_current_path customer_tickets_path
    assert_text "Meus tickets"
  end

  test "an agent signs in and lands on the queue" do
    visit new_user_session_path

    fill_in "E-mail", with: @agent.email
    fill_in "Senha", with: "password"
    click_on "Entrar"

    assert_current_path agent_tickets_path
    assert_text "Fila"
  end

  test "a wrong password shows an error" do
    visit new_user_session_path

    fill_in "E-mail", with: @customer.email
    fill_in "Senha", with: "wrong"
    click_on "Entrar"

    assert_text "E-mail ou senha inválidos."
    assert_current_path new_user_session_path
  end
end
