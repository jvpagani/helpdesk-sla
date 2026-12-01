require "test_helper"

class TicketQueueTest < ActiveSupport::TestCase
  def setup
    @customer = users(:customer)
    @breached = tickets(:breached)
    @on_track = tickets(:on_track)
    @resolved = tickets(:resolved_late)
    @other = tickets(:other_customer)
    @tickets = Ticket.all
  end

  test "has one column per status, each ordered by sla due time" do
    columns = TicketQueue.new(@tickets).columns

    assert_equal %w[open in_progress waiting_customer resolved], columns.keys
    assert_equal [ @breached, @other ], columns["open"].to_a
    assert_equal [ @on_track ], columns["in_progress"].to_a
    assert_empty columns["waiting_customer"]
    assert_equal [ @resolved ], columns["resolved"].to_a
  end

  test "a status filter keeps only that column" do
    columns = TicketQueue.new(@tickets, status: "open").columns

    assert_equal [ "open" ], columns.keys
  end

  test "filters by priority" do
    columns = TicketQueue.new(@tickets, priority: "low").columns

    assert_equal [ @other ], columns.values.flat_map(&:to_a)
  end

  test "filters by breached sla" do
    columns = TicketQueue.new(@tickets, breached: "1").columns

    assert_equal [ @breached ], columns.values.flat_map(&:to_a)
  end

  test "combines the filters" do
    columns = TicketQueue.new(@tickets, status: "in_progress", breached: "1").columns

    assert_equal [], columns.values.flat_map(&:to_a)
  end

  test "ignores unknown filter values" do
    columns = TicketQueue.new(@tickets, status: "nope", priority: "nope").columns

    assert_equal 4, columns.keys.size
    assert_equal 4, columns.values.sum(&:size)
  end

  test "the resolved column keeps only the 10 most recently resolved" do
    12.times do |i|
      Ticket.create!(title: "Resolvido #{i}", description: "Resolvido.", priority: :low, customer: @customer)
            .update_columns(status: "resolved", resolved_at: i.hours.ago)
    end

    resolved = TicketQueue.new(@tickets).columns["resolved"].to_a

    assert_equal 10, resolved.size
    assert_equal "Resolvido 0", resolved.first.title
  end

  test "filters by the responsible agent" do
    columns = TicketQueue.new(@tickets, agent: users(:agent)).columns

    assert_equal [ @on_track, @resolved ].sort_by(&:id), columns.values.flat_map(&:to_a).sort_by(&:id)
  end

  test "an active column shows 20 tickets per page and points to the next page" do
    22.times { |i| Ticket.create!(title: "Aberto #{i}", description: "Aberto.", priority: :low, customer: @customer) }
    queue = TicketQueue.new(@tickets)

    assert_equal 24, queue.total("open")
    assert_equal 20, queue.columns["open"].size
    assert_equal 2, queue.next_page("open", 1)
    assert_equal 4, queue.page("open", 2).size
    assert_nil queue.next_page("open", 2)
  end

  test "the next page continues the sla order" do
    22.times { |i| Ticket.create!(title: "Aberto #{i}", description: "Aberto.", priority: :low, customer: @customer) }
    queue = TicketQueue.new(@tickets)

    assert_operator queue.page("open", 1).last.sla_due_at, :<=, queue.page("open", 2).first.sla_due_at
    assert_empty queue.page("open", 1).to_a & queue.page("open", 2).to_a
  end
end
