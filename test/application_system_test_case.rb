require "test_helper"
require "capybara/selenium/driver"

Capybara::Selenium::Driver::ChromeDriver.prepend(Module.new do
  def reset!
    super
  rescue Selenium::WebDriver::Error::InvalidArgumentError
    execute_cdp("Network.clearBrowserCookies")
  end
end)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]

  include Devise::Test::IntegrationHelpers
end
