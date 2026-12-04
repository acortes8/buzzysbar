require "application_system_test_case"

class PlacesTest < ApplicationSystemTestCase
  setup do
    sign_in_as users(:one)
  end

  test "pinning a bar on the map from its edit page" do
    visit edit_place_url(places(:bar))
    find("[data-location-picker-target=map] .leaflet-container").click
    assert_selector "[data-location-picker-target=map] .leaflet-marker-icon"
    press "Update Place"

    assert_text "Place was successfully updated"
    assert places(:bar).reload.located?

    visit places_url
    assert_selector "#bar_map .leaflet-interactive", count: 1
  end

  test "homes hide the location picker" do
    visit edit_place_url(places(:bar))
    find("[data-location-picker-target=map] .leaflet-container").click
    select "Home", from: "Kind"
    assert_no_selector "[data-location-picker-target=section]", visible: true
    assert_equal "", find("#place_latitude", visible: false).value
  end
end
