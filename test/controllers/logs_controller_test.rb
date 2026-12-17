require "test_helper"

class LogsControllerTest < ActionDispatch::IntegrationTest
  setup do
    login_as users(:one)
  end

  test "should get new with the signed-in person checked" do
    get new_log_url
    assert_response :success
    assert_select "input[type=checkbox][value=?][checked]", people(:one).id.to_s
    assert_select "input[type=checkbox][value=?]:not([checked])", people(:guest).id.to_s
  end

  test "should prefill from an occasion" do
    get new_log_url(occasion_id: occasions(:tiki_night).id)
    assert_select "input[type=radio][name=?][value=?][checked]", "drink_log[occasion_id]", occasions(:tiki_night).id.to_s
    assert_select "[data-log-form-target=newPlace][hidden]"
  end

  test "should pick tonight's occasion" do
    occasion = logbooks(:family).occasions.create!(place: places(:bar), occurred_on: DrinkLog.tonight, people: [ people(:guest) ])

    get new_log_url
    assert_select "input[type=radio][name=?][value=?][checked]", "drink_log[occasion_id]", occasion.id.to_s
    assert_select "input[type=radio][name=?][value=?]:not([checked])", "drink_log[occasion_id]", DrinkLog::NEW_PLACE
    assert_select "input[type=checkbox][value=?][checked]", people(:guest).id.to_s
  end

  test "should list another night's occasions" do
    get new_log_url(occurred_on: occasions(:tiki_night).occurred_on)
    assert_select "#log_where label", /The Tiki Hut/
  end

  test "should only ask for a place when nothing was logged that night" do
    get new_log_url(occurred_on: "2026-10-02")
    assert_select "input[type=radio][name=?]", "drink_log[occasion_id]", count: 0
    assert_select "[data-log-form-target=newPlace]:not([hidden]) label", "Where"
  end

  test "should log a drink at a chosen occasion" do
    assert_difference("occasions(:tiki_night).tastings.count") do
      post log_url, params: { drink_log: { occasion_id: occasions(:tiki_night).id, drink_name: "Saturn" } }
    end
    assert_redirected_to occasion_url(occasions(:tiki_night))
  end

  test "should log a drink and go to its occasion" do
    post log_url, params: { drink_log: { place_name: "Lost Lake", drink_name: "Zombie", occurred_on: "2026-10-30", person_ids: [ people(:one).id ] } }

    occasion = Occasion.find_by!(place: Place.find_by!(name: "Lost Lake"))
    assert_redirected_to occasion_url(occasion)
    assert_equal "Zombie logged at Lost Lake.", flash[:notice]
  end

  test "should log a drink at a new home" do
    get new_log_url
    assert_select "input[type=radio][name=?][value=bar][checked]", "drink_log[place_kind]"

    post log_url, params: { drink_log: { place_name: "Grandma's house", place_kind: "home", drink_name: "Zombie" } }
    assert Place.find_by!(name: "Grandma's house").home?
  end

  test "should show errors when the drink is missing" do
    assert_no_difference("Tasting.count") do
      post log_url, params: { drink_log: { place_name: "Lost Lake", drink_name: "" } }
    end

    assert_response :unprocessable_entity
    assert_select "#error_explanation", /Drink name can't be blank/
  end

  test "requires login" do
    delete session_url
    get new_log_url
    assert_redirected_to new_session_url
  end
end
