require "application_system_test_case"

class SlaPreviewTest < ApplicationSystemTestCase
  def setup
    @customer = users(:customer)
  end

  test "the form previews the due time of the chosen priority" do
    travel_to Time.zone.local(2026, 12, 1, 9, 0) do
      sign_in @customer
      visit new_customer_ticket_path

      assert_text "Prazo de resposta: 02 de dezembro, 09:00"
      find("label", text: "Urgente").click
      assert_text "Prazo de resposta: 01 de dezembro, 13:00"
    end
  end
end
