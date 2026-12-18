require "test_helper"

class PlacesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @place = places(:bar)
    login_as users(:one)
  end

  test "should get index" do
    get places_url
    assert_response :success
  end

  test "shows bars we've been to or want to try on the map, and stamps the passport" do
    places(:bar).update!(latitude: 41.89, longitude: -87.63)
    wanted = logbooks(:family).places.create!(name: "Lost Lake", want_to_try: true, latitude: 41.92, longitude: -87.70)
    logbooks(:family).places.create!(name: "Pinned but never mind", latitude: 41.9, longitude: -87.6)

    get places_url
    pins = JSON.parse(css_select("[data-controller=bar-map]").first["data-bar-map-bars-value"])
    assert_equal [ places(:bar).name, wanted.name ].sort, pins.map { |pin| pin["name"] }.sort
    assert_equal 1, pins.find { |pin| pin["name"] == places(:bar).name }["visits"]
    assert_select "link[href*=leaflet]"

    assert_select "#passport li", 1
    assert_select "#passport li", text: /No. 1.*The Tiki Hut.*First visit October 1st, 2026/m
    assert_select "#passport", text: /1 bar visited · 1 on the wishlist/
  end

  test "without pinned bars, the places page says how to add one" do
    get places_url
    assert_select "[data-controller=bar-map]", count: 0
    assert_select "#bar_map", text: /Pin a bar on the map/
  end

  test "should save a bar's location" do
    patch place_url(places(:bar)), params: { place: { latitude: "41.893200", longitude: "-87.635200" } }
    assert_redirected_to place_url(places(:bar))
    assert_equal BigDecimal("41.8932"), places(:bar).reload.latitude
  end

  test "should get new" do
    get new_place_url
    assert_response :success
  end

  test "should create place" do
    assert_difference("Place.count") do
      post places_url, params: { place: { kind: "bar", name: "Another Bar" } }
    end

    assert_redirected_to place_url(Place.last)
  end

  test "should show place" do
    get place_url(@place)
    assert_response :success
    assert_select "a[href=?]", places_path, "← All places"
  end

  test "goes back to the visit it was opened from" do
    get place_url(@place, visit: occasions(:tiki_night).id)
    assert_select "a[href=?]", occasion_path(occasions(:tiki_night)), "← Back to the visit"
  end

  test "only goes back to a visit to this place" do
    get place_url(@place, visit: occasions(:neighbors_night).id)
    assert_select "a[href=?]", places_path, "← All places"
  end

  test "should get edit" do
    get edit_place_url(@place)
    assert_response :success
  end

  test "should update place" do
    patch place_url(@place), params: { place: { kind: @place.kind, name: @place.name } }
    assert_redirected_to place_url(@place)
  end

  test "should destroy place" do
    assert_difference("Place.count", -1) do
      delete place_url(places(:home))
    end

    assert_redirected_to places_url
  end

  test "should not destroy place with occasions" do
    assert_no_difference("Place.count") do
      delete place_url(places(:bar))
    end

    assert_redirected_to place_url(places(:bar))
    assert_equal "Can't be deleted while it has occasions", flash[:alert]
  end

  test "should publish a bar with a review" do
    place = logbooks(:family).places.create!(name: "Lava Lounge")
    patch place_url(place), params: { place: { published: "1", review: "Fire bowls!" } }
    assert place.reload.published?
    assert_equal "Fire bowls!", place.review

    get place_url(place)
    assert_select "a[href=?]", bar_path(place)
  end

  test "demo visitors can't publish places" do
    post demo_url
    place = DemoLogbook.user.logbook.places.bar.first

    get edit_place_url(place)
    assert_select "input[name=?]", "place[published]", count: 0

    patch place_url(place), params: { place: { published: "1" } }
    assert_not place.reload.published?
  end
end
