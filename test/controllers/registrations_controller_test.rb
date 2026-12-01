require "test_helper"

class RegistrationsControllerTest < ActionDispatch::IntegrationTest
  test "creates a customer even when the form sends role=agent" do
    assert_difference "User.count", 1 do
      post user_registration_path, params: { user: { name: "Ana Souza", email: "ana@example.com", password: "secret123", password_confirmation: "secret123", role: "agent" } }
    end

    assert User.find_by(email: "ana@example.com").customer?
    assert_redirected_to root_path
  end

  test "shows the errors and does not create the user" do
    assert_no_difference "User.count" do
      post user_registration_path, params: { user: { name: "", email: "ana@example.com", password: "secret123", password_confirmation: "outra" } }
    end

    assert_response :unprocessable_content
  end
end
