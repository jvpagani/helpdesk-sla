require "test_helper"

class PasswordScreensTest < ActionDispatch::IntegrationTest
  def setup
    @customer = users(:customer)
  end

  test "forgot password shows the email form in the auth card" do
    get new_user_password_path

    assert_response :success
    assert_dom "[data-auth-card] h1", text: "Esqueci minha senha"
    assert_dom "[data-auth-card] form input[type=email]"
    assert_dom "[data-auth-card] a[href=?]", new_user_session_path, text: "Voltar para o login"
  end

  test "reset password shows the new password form in the auth card" do
    token = @customer.send_reset_password_instructions

    get edit_user_password_path(reset_password_token: token)

    assert_response :success
    assert_dom "[data-auth-card] h1", text: "Criar nova senha"
    assert_dom "[data-auth-card] form input[type=password]", 2
  end

  test "sign in and sign up use the auth card" do
    get new_user_session_path
    assert_dom "[data-auth-card] h1", text: "Entrar"

    get new_user_registration_path
    assert_dom "[data-auth-card] h1", text: "Criar conta"
  end
end
