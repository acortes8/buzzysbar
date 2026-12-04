require "test_helper"

class StatsControllerTest < ActionDispatch::IntegrationTest
  setup do
    login_as users(:one)
  end

  test "shows the logbook's stats" do
    get stats_url
    assert_response :success
    assert_select "#totals dd", text: "1", count: 4
    assert_select "#most_logged a[href=?]", drink_path(drinks(:mai_tai))
    assert_select "#best_rated", text: /once it has 2 ratings/
    assert_select "#bars a[href=?]", place_path(places(:bar))
    assert_select "#people a[href=?]", person_path(people(:one))
    assert_select "#people a[href=?]", person_path(people(:neighbor)), count: 0
    assert_select "#by_month tbody tr", 12
  end

  test "the busiest month is labeled with its count" do
    occasions(:tiki_night).update!(occurred_on: Date.current)
    get stats_url
    assert_select "#by_month tbody tr:last-child td", "1"
    assert_select "#by_month span.font-semibold", "1"
  end

  test "the header's More menu is marked current on pages inside it" do
    get stats_url
    assert_select "#more-menu summary[aria-current=page]"
    assert_select "#more-menu a[aria-current=page]", "Stats"

    get drinks_url
    assert_select "#more-menu summary[aria-current]", count: 0
  end

  test "stats are private" do
    delete session_url
    get stats_url
    assert_redirected_to new_session_url
  end
end
