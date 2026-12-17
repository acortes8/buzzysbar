require "test_helper"

class OccasionsControllerTest < ActionDispatch::IntegrationTest
  setup do
    @occasion = occasions(:tiki_night)
    login_as users(:one)
  end

  test "home page is the occasions list" do
    get root_url
    assert_response :success
    assert_select "h1", "Occasions"
  end

  test "should get index" do
    get occasions_url
    assert_response :success
  end

  test "the list sends new occasions through logging a drink" do
    get occasions_url
    assert_select "a[href=?]", "/occasions/new", count: 0
    assert_select "p", /Logging a drink starts one/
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
