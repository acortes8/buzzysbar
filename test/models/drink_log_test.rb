require "test_helper"

class DrinkLogTest < ActiveSupport::TestCase
  include ActionDispatch::TestProcess::FixtureFile

  test "requires a place and a drink" do
    log = DrinkLog.new(logbook: logbooks(:family))
    assert_not log.save
    assert_includes log.errors[:place_name], "can't be blank"
    assert_includes log.errors[:drink_name], "can't be blank"
  end

  test "logging takes the drink and the bar off the wishlist" do
    drinks(:saturn).update!(want_to_try: true)
    place = logbooks(:family).places.create!(name: "Lost Lake", want_to_try: true)

    assert DrinkLog.new(logbook: logbooks(:family), place_name: "Lost Lake", drink_name: "Saturn").save
    assert_not drinks(:saturn).reload.want_to_try?
    assert_not place.reload.want_to_try?
  end

  test "defaults to tonight, which runs until 5 AM" do
    travel_to Time.zone.local(2026, 12, 17, 4, 59) do
      assert_equal Date.new(2026, 12, 16), DrinkLog.new.occurred_on
    end
    travel_to Time.zone.local(2026, 12, 17, 5, 0) do
      assert_equal Date.new(2026, 12, 17), DrinkLog.new.occurred_on
    end
  end

  test "picks the occasion logged to most recently that night, and who came" do
    later = logbooks(:family).occasions.create!(place: places(:home), occurred_on: occasions(:tiki_night).occurred_on, people: [ people(:guest) ])
    later.tastings.create!(drink: drinks(:saturn))

    log = DrinkLog.new(logbook: logbooks(:family), occurred_on: later.occurred_on, person_ids: [ people(:one).id ]).choose_occasion
    assert_equal later, log.occasion
    assert_equal [ people(:one).id, people(:guest).id ], log.person_ids
    assert_equal [ later, occasions(:tiki_night) ], log.occasions_that_night
  end

  test "picks the occasion at the place named" do
    log = DrinkLog.new(logbook: logbooks(:family), occurred_on: occasions(:tiki_night).occurred_on, place_name: "the tiki hut").choose_occasion
    assert_equal occasions(:tiki_night), log.occasion
  end

  test "picks a new place when nothing was logged that night" do
    log = DrinkLog.new(logbook: logbooks(:family), occurred_on: Date.new(2026, 10, 2)).choose_occasion
    assert_equal DrinkLog::NEW_PLACE, log.occasion_id
    assert_nil log.occasion
  end

  test "logs to the chosen occasion without a place name" do
    log = DrinkLog.new(logbook: logbooks(:family), occasion_id: occasions(:tiki_night).id.to_s, drink_name: "Saturn", occurred_on: Date.new(2026, 12, 1))

    assert_no_difference [ "Occasion.count", "Place.count" ] do
      assert log.save
    end
    assert_equal occasions(:tiki_night), log.tasting.occasion
  end

  test "somewhere else starts another occasion the same night" do
    log = DrinkLog.new(logbook: logbooks(:family), occasion_id: DrinkLog::NEW_PLACE, place_name: "Lost Lake", drink_name: "Saturn",
      occurred_on: occasions(:tiki_night).occurred_on)

    assert_difference("Occasion.count") { assert log.save }
    assert_equal "Lost Lake", log.tasting.occasion.place.name
  end

  test "needs a place name for somewhere else" do
    log = DrinkLog.new(logbook: logbooks(:family), occasion_id: DrinkLog::NEW_PLACE, drink_name: "Saturn")
    assert_not log.save
    assert_includes log.errors[:place_name], "can't be blank"
  end

  test "can't log to another logbook's occasion" do
    log = DrinkLog.new(logbook: logbooks(:family), occasion_id: occasions(:neighbors_night).id.to_s, drink_name: "Saturn")
    assert_no_difference("Tasting.count") { assert_not log.save }
    assert_includes log.errors[:occasion_id], "isn't in this logbook"
  end

  test "creates the place, drink, and occasion when they're new" do
    log = DrinkLog.new(logbook: logbooks(:family), place_name: "Lost Lake", drink_name: "Zombie")

    assert_difference([ "Place.count", "Drink.count", "Occasion.count", "Tasting.count" ], 1) do
      assert log.save
    end
    assert log.tasting.occasion.place.bar?
    assert_equal Date.current, log.tasting.occasion.occurred_on
  end

  test "a new place can be a home" do
    log = DrinkLog.new(logbook: logbooks(:family), place_name: "Grandma's house", place_kind: "home", drink_name: "Zombie")
    assert log.save
    assert log.tasting.occasion.place.home?
  end

  test "the kind doesn't change an existing place" do
    log = DrinkLog.new(logbook: logbooks(:family), place_name: places(:home).name, place_kind: "bar", drink_name: "Zombie")
    assert log.save
    assert places(:home).reload.home?
  end

  test "reuses existing names regardless of case and spacing" do
    log = DrinkLog.new(logbook: logbooks(:family), place_name: " the tiki HUT ", drink_name: "mai  tai", occurred_on: occasions(:tiki_night).occurred_on)

    assert_no_difference([ "Place.count", "Drink.count", "Occasion.count" ]) do
      assert log.save
    end
    assert_equal occasions(:tiki_night), log.tasting.occasion
    assert_equal drinks(:mai_tai), log.tasting.drink
  end

  test "a different date at the same place is a new occasion" do
    log = DrinkLog.new(logbook: logbooks(:family), place_name: "The Tiki Hut", drink_name: "Saturn", occurred_on: Date.new(2026, 10, 2))
    assert_difference("Occasion.count", 1) { assert log.save }
  end

  test "adds checked and newly named people without removing anyone" do
    log = DrinkLog.new(logbook: logbooks(:family), place_name: "The Tiki Hut", drink_name: "Saturn", occurred_on: occasions(:tiki_night).occurred_on,
      person_ids: [ "", people(:guest).id.to_s ], other_people: "Sam, guest, , sam")

    assert_difference("Person.count", 1) { assert log.save }
    assert_equal %w[ Guest One Sam ], occasions(:tiki_night).people.order(:name).pluck(:name)
  end

  test "only finds places, drinks and people in its own logbook" do
    log = DrinkLog.new(logbook: logbooks(:neighbors), place_name: "The Tiki Hut", drink_name: "Saturn",
      person_ids: [ people(:guest).id.to_s ], other_people: "One")

    assert log.save
    occasion = log.tasting.occasion
    assert_equal logbooks(:neighbors), occasion.logbook
    assert_equal logbooks(:neighbors), occasion.place.logbook
    assert_equal logbooks(:neighbors), log.tasting.drink.logbook
    assert_equal [ logbooks(:neighbors) ], occasion.people.map(&:logbook)
    assert_equal %w[ One ], occasion.people.map(&:name)
  end

  test "an invalid photo saves nothing" do
    log = DrinkLog.new(logbook: logbooks(:family), place_name: "Lost Lake", drink_name: "Zombie", photo: fixture_file_upload("notes.txt", "text/plain"))

    assert_no_difference([ "Place.count", "Drink.count", "Occasion.count", "Tasting.count" ]) do
      assert_not log.save
    end
    assert_includes log.errors[:base], "Photo must be a JPEG, PNG, GIF, WebP, or HEIC image"
  end

  test "for_occasion starts from the occasion, its date, and its people" do
    log = DrinkLog.for_occasion(occasions(:tiki_night))
    assert_equal logbooks(:family), log.logbook
    assert_equal occasions(:tiki_night), log.occasion
    assert_equal occasions(:tiki_night).occurred_on, log.occurred_on
    assert_equal [ people(:one).id ], log.person_ids
  end
end
