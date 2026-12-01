require "application_system_test_case"

class LoadMoreTest < ApplicationSystemTestCase
  def setup
    @agent = users(:agent)
    @customer = users(:customer)
    43.times { |i| Ticket.create!(title: "Aberto #{i}", description: "Aberto.", priority: :low, customer: @customer) }
  end

  test "scrolling to the end of a column loads the next pages" do
    sign_in @agent
    visit agent_tickets_path

    within("[data-column=open]") do
      assert_selector "[data-ticket-title]", count: 20
      scroll_to find("turbo-frame#column_open_page_2")
      assert_selector "[data-ticket-title]", minimum: 40
      scroll_to find("turbo-frame#column_open_page_3")
      assert_selector "[data-ticket-title]", count: 45
    end
  end
end
