require "test_helper"

class TicketTransitionsTest < ActiveSupport::TestCase
  def setup
    @ticket = tickets(:on_track)
    @open_ticket = tickets(:breached)
    @agent = users(:agent)
    @allowed = [
      %w[open in_progress],
      %w[in_progress waiting_customer],
      %w[in_progress resolved],
      %w[waiting_customer in_progress],
      %w[waiting_customer resolved],
      %w[resolved in_progress]
    ]
  end

  test "allows the transitions from the plan" do
    @allowed.each do |from, to|
      @ticket.update_column(:status, from)
      @ticket.status = to

      assert @ticket.valid?, "#{from} -> #{to} should be allowed"
    end
  end

  test "blocks every other transition" do
    statuses = Ticket.statuses.keys
    blocked = statuses.product(statuses).reject { |from, to| from == to || @allowed.include?([ from, to ]) }

    blocked.each do |from, to|
      @ticket.update_column(:status, from)
      @ticket.status = to

      assert_not @ticket.valid?, "#{from} -> #{to} should be blocked"
      assert @ticket.errors[:status].any?
    end
  end

  test "resolving fills resolved_at" do
    freeze_time do
      @ticket.update!(status: :resolved)

      assert_equal Time.current, @ticket.resolved_at
    end
  end

  test "reopening clears resolved_at" do
    @ticket.update!(status: :resolved)
    @ticket.update!(status: :in_progress)

    assert_nil @ticket.resolved_at
  end

  test "assign! sets the agent and moves the ticket to in progress" do
    @open_ticket.assign!(@agent)

    @open_ticket.reload
    assert_equal @agent, @open_ticket.agent
    assert @open_ticket.in_progress?
  end

  test "moving an open ticket to in progress takes it" do
    assert @open_ticket.move_to("in_progress", agent: @agent)

    @open_ticket.reload
    assert @open_ticket.in_progress?
    assert_equal @agent, @open_ticket.agent
  end

  test "moving to an allowed status changes only the status" do
    assert @ticket.move_to("waiting_customer", agent: users(:other_agent))

    @ticket.reload
    assert @ticket.waiting_customer?
    assert_equal @agent, @ticket.agent
  end

  test "moving to a status that is not allowed is refused" do
    assert_not @ticket.move_to("open", agent: @agent)

    assert @ticket.reload.in_progress?
  end
end
