require "test_helper"

class DemoAccountsTest < ActionDispatch::IntegrationTest
  def setup
    @demo = User.create!(name: "Camila Reis", email: "camila@helpdesk.test", password: "password", role: :agent)
  end

  def teardown
    Rails.configuration.x.demo_accounts = false
  end

  test "the sign in page has no demo accounts by default" do
    get new_user_session_path

    assert_dom "[data-demo-accounts]", count: 0
  end

  test "when enabled the sign in page offers a button for each demo account" do
    Rails.configuration.x.demo_accounts = true

    get new_user_session_path

    assert_dom "[data-demo-accounts] form[action=?]", user_session_path do
      assert_dom "input[type=hidden][name='user[email]'][value=?]", @demo.email
      assert_dom "button", text: /Camila Reis/
    end
  end

  test "a demo account button signs in" do
    post user_session_path, params: { user: { email: @demo.email, password: "password" } }

    assert_redirected_to root_path
  end
end
