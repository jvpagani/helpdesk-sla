require "test_helper"

class PriorityIndicatorComponentTest < ViewComponent::TestCase
  def setup
    @labels = { urgent: "Urgente", high: "Alta", medium: "Média", low: "Baixa" }
  end

  test "shows the priority in portuguese" do
    @labels.each do |priority, label|
      render_inline PriorityIndicatorComponent.new(priority: priority.to_s)

      assert_selector "span", text: label
    end
  end
end
