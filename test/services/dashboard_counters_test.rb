require "test_helper"

class DashboardCountersTest < ActiveSupport::TestCase
  def setup
    @counters = DashboardCounters.new(Ticket.all)
  end

  test "lists the counters in order" do
    assert_equal %w[open in_progress waiting_customer breached], DashboardCounters.kinds
  end

  test "counts the tickets of each counter" do
    assert_equal 2, @counters.count("open")
    assert_equal 1, @counters.count("in_progress")
    assert_equal 0, @counters.count("waiting_customer")
    assert_equal 1, @counters.count("breached")
  end

  test "gives the queue filters of each counter" do
    assert_equal({ status: "open" }, @counters.filters("open"))
    assert_equal({ breached: "1" }, @counters.filters("breached"))
  end

  test "knows which counters exist" do
    assert DashboardCounters.kind?("open")
    assert_not DashboardCounters.kind?("nope")
  end
end
