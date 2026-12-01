require "test_helper"

class StatusBadgeComponentTest < ViewComponent::TestCase
  def setup
    @labels = { open: "Aberto", in_progress: "Em atendimento", waiting_customer: "Aguardando cliente", resolved: "Resolvido" }
  end

  test "shows the status in portuguese" do
    @labels.each do |status, label|
      render_inline StatusBadgeComponent.new(status: status.to_s)

      assert_selector "span", text: label
    end
  end
end
