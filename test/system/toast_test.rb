require "application_system_test_case"

class ToastTest < ApplicationSystemTestCase
  def setup
    @customer = users(:customer)
  end

  test "a flash message goes away by itself" do
    sign_in @customer

    visit new_user_session_path

    assert_text "Você já está logado."
    assert_no_text "Você já está logado.", wait: 6
  end

  test "a flash message stays while the mouse is over it" do
    sign_in @customer
    visit new_user_session_path

    find("#toasts p", text: "Você já está logado.").hover
    sleep 5
    assert_text "Você já está logado."

    find("h1").hover
    assert_no_text "Você já está logado.", wait: 6
  end
end
