require "test_helper"

class AuthCardComponentTest < ViewComponent::TestCase
  test "shows the title and the content inside a centered card" do
    render_inline(AuthCardComponent.new(title: "Entrar")) { "Formulário" }

    assert_selector "[data-auth-card] h1", text: "Entrar"
    assert_selector "[data-auth-card]", text: "Formulário"
  end
end
