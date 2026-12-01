require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @params = { name: "Ana Souza", email: "ana@example.com", password: "secret123", password_confirmation: "secret123" }
  end

  test "creates a customer even when the form sends role=agent" do
    assert_difference "User.count", 1 do
      post user_registration_path, params: { user: @params.merge(role: "agent") }
    end

    assert User.find_by(email: @params[:email]).customer?
    assert_redirected_to root_path
  end

  test "shows each error next to its field and does not create the user" do
    assert_no_difference "User.count" do
      post user_registration_path, params: { user: @params.merge(name: "", password_confirmation: "outra") }
    end

    assert_response :unprocessable_content
    assert_select "div:has(> #user_name)", text: /Nome não pode ficar em branco/
    assert_select "div:has(> #user_password_confirmation)", text: /Confirmação da senha não é igual a Senha/
    assert_select "div:has(> #user_email) span", count: 0
  end
end
