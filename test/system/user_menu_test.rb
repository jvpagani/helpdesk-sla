require "application_system_test_case"

class UserMenuTest < ApplicationSystemTestCase
  def setup
    @customer = users(:customer)
    sign_in @customer
    visit customer_tickets_path
  end

  test "the user menu opens and closes with Esc" do
    assert_no_button "Sair"

    find("nav summary").click
    assert_button "Sair"

    find("body").send_keys(:escape)
    assert_no_button "Sair"
  end

  test "a click outside closes the user menu" do
    find("nav summary").click
    assert_button "Sair"

    find("h1").click
    assert_no_button "Sair"
  end

  test "signing out from the user menu" do
    find("nav summary").click
    click_on "Sair"

    assert_current_path new_user_session_path
  end
end
