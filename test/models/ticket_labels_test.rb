require "test_helper"

class TicketLabelsTest < ActiveSupport::TestCase
  def setup
    @in_progress = tickets(:on_track)
    @open = tickets(:breached)
  end

  test "status and priority names come from the locale" do
    assert_equal "Aguardando cliente", Ticket.human_status("waiting_customer")
    assert_equal "Média", Ticket.human_priority(:medium)
  end

  test "an unknown status is shown as it came" do
    assert_equal "nope", Ticket.human_status("nope")
  end

  test "next statuses are the transitions allowed from the current one" do
    assert_equal %w[waiting_customer resolved], @in_progress.next_statuses
    assert_equal %w[in_progress], @open.next_statuses
  end

  test "the active tab lists unresolved tickets by sla due time" do
    assert_equal [ tickets(:breached), tickets(:on_track), tickets(:other_customer) ], Ticket.in_tab("active").to_a
  end

  test "the resolved tab lists resolved tickets" do
    assert_equal [ tickets(:resolved_late) ], Ticket.in_tab("resolved").to_a
  end
end
