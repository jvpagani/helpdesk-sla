require "test_helper"

class EmptyStateComponentTest < ViewComponent::TestCase
  def setup
    @params = { title: "Nenhum ticket ativo", message: "Abra um ticket." }
  end

  test "shows the title and the message" do
    render_inline EmptyStateComponent.new(**@params)

    assert_text "Nenhum ticket ativo"
    assert_text "Abra um ticket."
    assert_no_selector "a"
  end

  test "shows the action link when given" do
    render_inline EmptyStateComponent.new(**@params, link_text: "Abrir ticket", link_path: "/customer/tickets/new")

    assert_link "Abrir ticket", href: "/customer/tickets/new"
  end
end
