require "test_helper"

class OccasionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @occasion = occasions(:tiki_night)
    login_as users(:one)
  end

  test "home page is the logbook" do
    get root_url
    assert_response :success
    assert_select "h1", "Logbook"
  end

  test "should get index" do
    get occasions_url
    assert_response :success
  end

  test "groups occasions on the same date into one night, in the order we went" do
    later = logbooks(:family).occasions.create!(place: places(:home), occurred_on: @occasion.occurred_on)
    other_night = logbooks(:family).occasions.create!(place: places(:home), occurred_on: @occasion.occurred_on - 1)

    get occasions_url
    assert_select "#occasions > article", 2
    assert_select "#night_#{@occasion.occurred_on.iso8601} section", 2 do |sections|
      assert_equal [ dom_id(@occasion), dom_id(later) ], sections.map { |section| section["id"] }
    end
    assert_select "#night_#{other_night.occurred_on.iso8601} section##{dom_id(other_night)}"
  end

  test "the logbook has no new-occasion button" do
    get occasions_url
    assert_select "a[href=?]", "/occasions/new", count: 0
  end

  test "there's no page for a new occasion" do
    get "/occasions/new"
    assert_response :not_found
  end

  test "editing can move an occasion to a new home" do
    assert_difference "Place.count" do
      patch occasion_url(@occasion), params: { occasion: { place_name: "  Grandma's   house ", place_kind: "home" } }
    end

    place = @occasion.reload.place
    assert_equal [ "Grandma's house", "home", logbooks(:family) ], [ place.name, place.kind, place.logbook ]
  end

  test "the kind doesn't change an existing place" do
    patch occasion_url(@occasion), params: { occasion: { place_name: places(:home).name, place_kind: "bar" } }
    assert_equal places(:home), @occasion.reload.place
    assert places(:home).reload.home?
  end

  test "should not update occasion without a place" do
    assert_no_difference "Place.count" do
      patch occasion_url(@occasion), params: { occasion: { place_name: " " } }
    end
    assert_response :unprocessable_entity
  end

  test "should show occasion" do
    get occasion_url(@occasion)
    assert_response :success
    assert_select "h1 a", 0
    assert_select "#visit-menu a[href=?]", place_path(places(:bar), visit: @occasion.id), "View bar"
    assert_select "#visit-menu a[href=?]", edit_occasion_path(@occasion), "Edit visit"
    assert_select "form[action=?] button[data-turbo-confirm*=?]", occasion_path(@occasion), "The Tiki Hut on October 1st, 2026, with its 1 drink", text: "Delete visit"
  end

  test "shows a map for a bar with a location, and none for a home" do
    places(:bar).update!(latitude: 41.8902, longitude: -87.6264)
    get occasion_url(@occasion)
    assert_select "#visit_map[data-controller=bar-map]"
    assert_select "link[rel=stylesheet][href*=leaflet]"

    home_visit = logbooks(:family).occasions.create!(place: places(:home), occurred_on: @occasion.occurred_on)
    get occasion_url(home_visit)
    assert_select "#visit_map", 0
    assert_select "link[rel=stylesheet][href*=leaflet]", 0
  end

  test "should get edit" do
    get edit_occasion_url(@occasion)
    assert_response :success
  end

  test "should update occasion" do
    patch occasion_url(@occasion), params: { occasion: { notes: "Updated", person_ids: [ people(:guest).id ] } }
    assert_redirected_to occasion_url(@occasion)
    assert_equal [ people(:guest) ], @occasion.reload.people.to_a
  end

  test "should destroy occasion" do
    assert_difference("Occasion.count", -1) do
      delete occasion_url(@occasion)
    end

    assert_redirected_to occasions_url
  end
end
