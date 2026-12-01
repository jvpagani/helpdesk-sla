require "test_helper"

class SlaBadgeComponentTest < ViewComponent::TestCase
  def setup
    @breached = tickets(:breached)
    @on_track = tickets(:on_track)
  end

  test "a breached ticket says it broke, not only with color" do
    render_inline SlaBadgeComponent.new(ticket: @breached)

    assert_selector "span[data-sla-state=breached]", text: /estourou há/
  end

  test "a ticket on track says when it is due" do
    render_inline SlaBadgeComponent.new(ticket: @on_track)

    assert_selector "span[data-sla-state=on_track]", text: /vence em/
  end
end
