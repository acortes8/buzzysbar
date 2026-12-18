require "application_system_test_case"

class LoggingTest < ApplicationSystemTestCase
  setup do
    sign_in_as users(:one)
  end

  test "logging a drink at a new bar with only its name" do
    press "Log a drink"
    enter "Drink", with: "Zombie"
    enter "Where", with: "Lost Lake"
    press "Log it"

    assert_text "Zombie logged at Lost Lake."
    assert_selector "h3", text: "Zombie"
  end

  test "the next drink of the night goes to tonight's occasion" do
    logbooks(:family).occasions.create!(place: places(:bar), occurred_on: DrinkLog.tonight)

    press "Log a drink"
    assert_selector "label.choice", text: "The Tiki Hut"
    assert_no_field "Place name"
    enter "Drink", with: "Saturn"
    press "Log it"

    assert_text "Saturn logged at The Tiki Hut."
  end

  test "a second bar the same night, and another night's occasions" do
    logbooks(:family).occasions.create!(place: places(:bar), occurred_on: DrinkLog.tonight)

    press "Log a drink"
    find("label.choice", text: "Somewhere else").execute_script("this.click()")
    enter "Drink", with: "Zombie"
    enter "Place name", with: "Lost Lake"
    press "Log it"
    assert_text "Zombie logged at Lost Lake."

    press "Log a drink"
    assert_selector "label.choice", text: "Lost Lake"
    find("summary", text: "Date, who came").execute_script("this.click()")
    enter "Date", with: "2026-10-02"
    assert_no_selector "label.choice"
    assert_field "Where"
    enter "Date", with: occasions(:tiki_night).occurred_on.iso8601
    assert_selector "label.choice", text: "The Tiki Hut"
    assert_no_selector "label.choice", text: "Lost Lake"
  end

  test "editing a visit from its menu" do
    visit occasion_url(occasions(:tiki_night))
    assert_no_link "The Tiki Hut"
    assert_no_link "Edit visit"
    find("#visit-menu summary").execute_script("this.click()")
    press "Edit visit"

    assert_selector "h1", text: "Editing visit"
  end

  test "logging another drink at the same occasion, then rating it" do
    occasions(:tiki_night).update!(occurred_on: DrinkLog.tonight)

    press "Log a drink"
    enter "Drink", with: "Saturn"
    press "Log it"

    assert_text "Saturn logged at The Tiki Hut."
    assert_selector "h3", text: "Saturn"
    assert_selector "h3", text: "Mai Tai"

    within "##{dom_id(Tasting.find_by!(drink: drinks(:saturn)))}" do
      find("summary").execute_script("this.click()")
      press "Rate or edit"
    end
    enter "tasting[ratings_attributes][0][score]", with: "4.5"
    press "Update Tasting"

    assert_text "Saturn was updated."
    assert_text "Average 4.5 / 5"
  end
end
