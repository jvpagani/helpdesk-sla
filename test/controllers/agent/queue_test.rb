require "test_helper"

class Agent::QueueTest < ActionDispatch::IntegrationTest
  def setup
    @agent = users(:agent)
    @customer = users(:customer)
    @breached = tickets(:breached)
    @on_track = tickets(:on_track)
    @resolved = tickets(:resolved_late)
    @other = tickets(:other_customer)
    sign_in @agent
  end

  test "the queue has one column per status, each ordered by sla due time" do
    get agent_tickets_path

    assert_equal [ @breached.title, @other.title ], titles_in(:open)
    assert_equal [ @on_track.title ], titles_in(:in_progress)
    assert_equal [], titles_in(:waiting_customer)
    assert_equal [ @resolved.title ], titles_in(:resolved)
  end

  test "filters by status" do
    get agent_tickets_path(status: "open")

    assert_dom "[data-column]", 1
    assert_equal [ @breached.title, @other.title ], titles_in(:open)
  end

  test "filters by priority" do
    get agent_tickets_path(priority: "low")

    assert_equal [ @other.title ], all_titles
  end

  test "filters by breached sla" do
    get agent_tickets_path(breached: "1")

    assert_equal [ @breached.title ], all_titles
  end

  test "combines the filters" do
    get agent_tickets_path(status: "open", priority: "high")
    assert_equal [ @breached.title ], all_titles

    get agent_tickets_path(status: "in_progress", breached: "1")
    assert_equal [], all_titles
  end

  test "the form keeps the chosen filters" do
    get agent_tickets_path(status: "open", priority: "high", breached: "1")

    assert_dom "select[name=status] option[selected][value=open]"
    assert_dom "select[name=priority] option[selected][value=high]"
    assert_dom "input[type=checkbox][name=breached][checked]"
  end

  test "a breached card stands out with the breached badge" do
    get agent_tickets_path

    assert_dom "#ticket_#{@breached.id}[data-breached]" do
      assert_dom "[data-sla-state=breached]", text: /estourou há/
    end
    assert_dom "#ticket_#{@other.id}[data-breached]", count: 0
  end

  test "the resolved column shows only the most recent ones" do
    12.times do |i|
      Ticket.create!(title: "Resolvido #{i}", description: "Resolvido.", priority: :low, customer: @customer)
            .update_columns(status: "resolved", resolved_at: i.hours.ago)
    end

    get agent_tickets_path

    assert_equal 10, titles_in(:resolved).size
    assert_equal "Resolvido 0", titles_in(:resolved).first
  end

  private
    def titles_in(status)
      css_select("[data-column=#{status}] [data-ticket-title]").map { it.text.strip }
    end

    def all_titles
      css_select("[data-ticket-title]").map { it.text.strip }
    end
end
