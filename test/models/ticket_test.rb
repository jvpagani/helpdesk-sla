require "test_helper"

class TicketTest < ActiveSupport::TestCase
  def setup
    @customer = users(:customer)
    @attributes = { title: "Cobrança duplicada no cartão", description: "Apareceram duas cobranças na fatura.", customer: @customer }
    @opened_at = Time.zone.local(2026, 12, 1, 9, 0)
    @urgent = travel_to(@opened_at) { Ticket.create!(@attributes.merge(priority: :urgent)) }
  end

  test "sla is on track while more than 25% of the window is left" do
    travel_to(@opened_at + 2.hours) { assert_equal :on_track, @urgent.sla_state }
  end

  test "sla is at risk once 25% of the window or less is left" do
    travel_to(@opened_at + 3.hours) { assert_equal :at_risk, @urgent.sla_state }
    travel_to(@opened_at + 4.hours) { assert_equal :at_risk, @urgent.sla_state }
  end

  test "sla is breached after the due time while still active" do
    travel_to(@opened_at + 4.hours + 1.minute) { assert_equal :breached, @urgent.sla_state }
  end

  test "sla is met when resolved by the due time" do
    @urgent.update_columns(status: "resolved", resolved_at: @opened_at + 4.hours)

    travel_to(@opened_at + 2.days) { assert_equal :met, @urgent.sla_state }
  end

  test "sla is missed when resolved after the due time" do
    @urgent.update_columns(status: "resolved", resolved_at: @opened_at + 5.hours)

    travel_to(@opened_at + 2.days) { assert_equal :missed, @urgent.sla_state }
  end

  test "sets sla_due_at from the priority when created" do
    freeze_time do
      { urgent: 4, high: 8, medium: 24, low: 72 }.each do |priority, hours|
        ticket = Ticket.create!(@attributes.merge(priority: priority))

        assert_equal hours.hours.from_now, ticket.sla_due_at, "priority #{priority}"
      end
    end
  end

  test "starts open and without an agent" do
    ticket = Ticket.create!(@attributes.merge(priority: :high))

    assert ticket.open?
    assert_nil ticket.agent
  end

  test "requires title, description and a valid priority" do
    ticket = Ticket.new(customer: @customer, priority: "critical")

    assert_not ticket.valid?
    assert ticket.errors[:title].any?
    assert ticket.errors[:description].any?
    assert ticket.errors[:priority].any?
  end

  test "active leaves resolved tickets out" do
    assert_includes Ticket.active, tickets(:breached)
    assert_includes Ticket.active, tickets(:on_track)
    assert_not_includes Ticket.active, tickets(:resolved_late)
  end

  test "sla_breached lists active tickets past the due time" do
    assert_includes Ticket.sla_breached, tickets(:breached)
    assert_not_includes Ticket.sla_breached, tickets(:on_track)
    assert_not_includes Ticket.sla_breached, tickets(:resolved_late)
  end

  test "computes the sla due time of a priority from a given time" do
    assert_equal @opened_at + 4.hours, Ticket.sla_due_at_for("urgent", from: @opened_at)
    assert_equal @opened_at + 72.hours, Ticket.sla_due_at_for(:low, from: @opened_at)
  end
end
