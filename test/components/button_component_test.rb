require "test_helper"

class ButtonComponentTest < ViewComponent::TestCase
  test "with an href it renders a link" do
    render_inline ButtonComponent.new("Abrir ticket", href: "/customer/tickets/new")

    assert_selector "a[href='/customer/tickets/new']", text: "Abrir ticket"
  end

  test "with an href and a method it renders a button inside a form" do
    render_inline ButtonComponent.new("Assumir", href: "/agent/tickets/1/assignment", method: :post)

    assert_selector "form[action='/agent/tickets/1/assignment'][method=post] button", text: "Assumir"
  end

  test "without an href it renders a button of the given type" do
    render_inline ButtonComponent.new("Entrar", type: :submit)

    assert_selector "button[type=submit]", text: "Entrar"
  end

  test "each variant has its own look" do
    render_inline ButtonComponent.new("Salvar", type: :submit, variant: :secondary)
    assert_selector "button.border.bg-white"

    render_inline ButtonComponent.new("Salvar", type: :submit, variant: :primary)
    assert_selector "button.bg-ink.text-white"
  end

  test "the back variant shows an arrow before the label" do
    render_inline ButtonComponent.new("Meus tickets", href: "/customer/tickets", variant: :back)

    assert_selector "a[href='/customer/tickets'] svg[aria-hidden=true] + span", text: "Meus tickets"
  end

  test "block takes the full width" do
    render_inline ButtonComponent.new("Enviar", type: :submit, block: true)

    assert_selector "button.w-full"
  end

  test "extra html attributes are passed through" do
    render_inline ButtonComponent.new("Ver fila", href: "/agent/tickets", data: { turbo_frame: "_top" })

    assert_selector "a[data-turbo-frame=_top]"
  end

  test "the content block replaces the label" do
    render_inline(ButtonComponent.new(href: "/users/sign_in", method: :post, variant: :secondary)) { "Camila Reis" }

    assert_selector "button", text: "Camila Reis"
  end
end
