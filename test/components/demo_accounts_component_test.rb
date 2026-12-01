require "test_helper"

class DemoAccountsComponentTest < ViewComponent::TestCase
  def setup
    @agent = User.new(name: "Camila Reis", email: "camila@helpdesk.test", role: :agent)
    @customer = User.new(name: "Marina Alves", email: "marina@helpdesk.test", role: :customer)
  end

  test "shows a sign in button for each account with its role" do
    render_inline DemoAccountsComponent.new(users: [ @agent, @customer ])

    assert_selector "button", text: /Camila Reis.*Agent/m
    assert_selector "button", text: /Marina Alves.*Customer/m
  end
end
