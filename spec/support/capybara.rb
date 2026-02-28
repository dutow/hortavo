require "capybara/rspec"
require "selenium-webdriver"

Capybara.register_driver :selenium_firefox_headless do |app|
  options = Selenium::WebDriver::Firefox::Options.new
  options.add_argument("-headless")
  options.add_argument("--width=1400")
  options.add_argument("--height=900")

  Capybara::Selenium::Driver.new(app, browser: :firefox, options: options)
end

Capybara.javascript_driver = :selenium_firefox_headless
