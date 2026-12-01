require "application_system_test_case"

class ComposerTest < ApplicationSystemTestCase
  def setup
    @customer = users(:customer)
    @ticket = tickets(:breached)
    sign_in @customer
    visit customer_ticket_path(@ticket)
  end

  test "ctrl and enter sends the comment" do
    find_field("Responder").send_keys("Enviado pelo atalho", [ :control, :enter ])

    within("#comments") { assert_text "Enviado pelo atalho" }
  end

  test "the textarea grows with the text" do
    field = find_field("Responder")
    before = evaluate_script("arguments[0].offsetHeight", field)

    field.send_keys((1..8).map(&:to_s).join("\n"))

    assert_operator evaluate_script("arguments[0].offsetHeight", field), :>, before
  end
end
