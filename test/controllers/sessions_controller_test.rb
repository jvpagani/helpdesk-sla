require "test_helper"

class SessionsControllerTest < ActionDispatch::IntegrationTest
  def setup
    @customer = users(:customer)
  end

  test "a wrong password shows an error and does not sign in" do
    post user_session_path, params: { user: { email: @customer.email, password: "wrong" } }

    assert_response :unprocessable_content
    assert_select "#toasts", text: "E-mail ou senha inválidos."

    get root_path
    assert_redirected_to new_user_session_path
  end
end
