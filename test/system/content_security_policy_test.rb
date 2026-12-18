require "application_system_test_case"

# Visits the main pages and fails on anything the browser blocks under the
# content security policy, so a new script, style or image source can't
# break a page quietly.
class ContentSecurityPolicyTest < ApplicationSystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ] do |options|
    options.add_option("goog:loggingPrefs", { browser: "ALL" })
  end

  test "nothing on the main pages is blocked" do
    DemoLogbook.reset!
    logbook = DemoLogbook.user.logbook
    visit new_session_url
    press "Try the demo"
    assert_selector "#demo-banner"

    recipe = logbook.recipes.first
    place = logbook.places.located.first
    [ root_url, drinks_url, drink_url(logbook.drinks.first), recipes_url, recipe_url(recipe), edit_recipe_url(recipe),
      home_bar_url, tonight_home_bar_url, wishlist_url, stats_url, places_url, edit_place_url(place), new_log_url,
      rankings_url, bars_url, cocktails_url ].each do |url|
      visit url
      assert_selector "main"
      assert_empty csp_violations, "Blocked on #{url}"
    end

    visit places_url
    assert_selector "#bar_map .leaflet-tile-loaded"
    assert_empty csp_violations

    visit occasion_url(logbook.occasions.joins(:place).merge(Place.located).first)
    assert_selector "#visit_map .leaflet-tile-loaded"
    assert_empty csp_violations
  end

  private
    def csp_violations
      page.driver.browser.logs.get(:browser).map(&:message).grep(/Content Security Policy/)
    end
end
