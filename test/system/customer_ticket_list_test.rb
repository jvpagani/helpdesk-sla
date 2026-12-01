require "application_system_test_case"

class CustomerTicketListTest < ApplicationSystemTestCase
  def setup
    @customer = users(:customer)
    @ticket = tickets(:breached)
  end

  def teardown
    page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
  end

  test "the list fits a 375px phone and opens the ticket" do
    page.driver.browser.execute_cdp("Emulation.setDeviceMetricsOverride", width: 375, height: 812, deviceScaleFactor: 1, mobile: true)
    sign_in @customer

    visit customer_tickets_path

    assert evaluate_script("document.documentElement.scrollWidth <= document.documentElement.clientWidth")
    click_on @ticket.title
    assert_selector "h1", text: @ticket.title
  end
end
