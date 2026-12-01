require "application_system_test_case"

class ResponsiveTest < ApplicationSystemTestCase
  def setup
    @customer = users(:customer)
    @agent = users(:agent)
    @ticket = tickets(:breached)
    page.driver.browser.execute_cdp("Emulation.setDeviceMetricsOverride", width: 375, height: 812, deviceScaleFactor: 1, mobile: true)
  end

  def teardown
    page.driver.browser.execute_cdp("Emulation.clearDeviceMetricsOverride")
  end

  test "visitor screens fit a 375px phone" do
    [ new_user_session_path, new_user_registration_path, new_user_password_path ].each do |path|
      visit path
      assert_fits path
    end
  end

  test "customer screens fit a 375px phone" do
    sign_in @customer

    [ customer_tickets_path, customer_tickets_path(tab: "resolved"), new_customer_ticket_path, customer_ticket_path(@ticket) ].each do |path|
      visit path
      assert_fits path
    end
  end

  test "agent screens fit a 375px phone" do
    sign_in @agent

    [ agent_tickets_path, agent_tickets_path(agent: "me"), agent_ticket_path(@ticket) ].each do |path|
      visit path
      assert_fits path
    end
  end

  private
    def assert_fits(path)
      overflow = evaluate_script("document.documentElement.scrollWidth - document.documentElement.clientWidth")
      assert_equal 0, overflow, "#{path} scrolls sideways by #{overflow}px"
    end
end
