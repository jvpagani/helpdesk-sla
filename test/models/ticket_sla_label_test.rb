require "test_helper"

class TicketSlaLabelTest < ActiveSupport::TestCase
  def setup
    @now = Time.zone.local(2026, 12, 1, 9, 0)
    @ticket = Ticket.new(priority: :low, sla_due_at: @now + 3.hours + 20.minutes)
  end

  test "an active ticket shows how long until it is due" do
    travel_to(@now) { assert_equal "vence em 3h 20min", @ticket.sla_label }
  end

  test "less than an hour shows only minutes" do
    @ticket.sla_due_at = @now + 45.minutes

    travel_to(@now) { assert_equal "vence em 45min", @ticket.sla_label }
  end

  test "more than a day shows days and hours" do
    @ticket.sla_due_at = @now + 2.days + 5.hours + 10.minutes

    travel_to(@now) { assert_equal "vence em 2d 5h", @ticket.sla_label }
  end

  test "a breached ticket shows how long ago it broke" do
    @ticket.sla_due_at = @now - 1.hour - 12.minutes

    travel_to(@now) { assert_equal "estourou há 1h 12min", @ticket.sla_label }
  end

  test "a ticket resolved in time says so" do
    @ticket.resolved_at = @ticket.sla_due_at - 1.hour

    assert_equal "resolvido no prazo", @ticket.sla_label
  end

  test "a ticket resolved late says so" do
    @ticket.resolved_at = @ticket.sla_due_at + 1.hour

    assert_equal "resolvido fora do prazo", @ticket.sla_label
  end
end
