require "test_helper"

class ToastComponentTest < ViewComponent::TestCase
  test "shows a notice by default" do
    render_inline ToastComponent.new(message: "Comentário enviado.")

    assert_selector "p[data-kind=notice]", text: "Comentário enviado."
  end

  test "closes itself after 4 seconds" do
    render_inline ToastComponent.new(message: "Comentário enviado.")

    assert_selector "p[data-controller=toast][data-toast-delay-value='4000']"
  end

  test "shows an alert" do
    render_inline ToastComponent.new(message: "Algo deu errado.", kind: "alert")

    assert_selector "p[data-kind=alert]", text: "Algo deu errado."
  end

  test "a toast without delay stays on screen" do
    render_inline ToastComponent.new(message: "Fixo", delay: nil)

    assert_selector "p", text: "Fixo"
    assert_no_selector "[data-controller=toast]"
  end
end
