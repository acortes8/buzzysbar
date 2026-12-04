require "test_helper"

class DemoLogbookTest < ActiveSupport::TestCase
  test "creates the demo user, logbook and records" do
    logbook = DemoLogbook.reset!

    assert_equal logbook, DemoLogbook.user.logbook
    assert_equal DemoLogbook::OCCASIONS.size, logbook.occasions.count
    assert_equal DemoLogbook::PEOPLE.sort, logbook.people.pluck(:name).sort
    assert_equal "You", DemoLogbook.user.person.name
    assert logbook.occasions.joins(tastings: :ratings).exists?
  end

  test "builds recipes, with a riff and tastings that used them, none of them public" do
    logbook = DemoLogbook.reset!

    assert_equal DemoLogbook::RECIPES.size, logbook.recipes.count
    assert_equal "Mai Tai", logbook.recipes.find_by!(title: "Homemade Orgeat Mai Tai").based_on.title
    assert_equal DemoLogbook::BOOK, logbook.recipes.find_by!(title: "Painkiller").book.title
    assert Tasting.where(occasion: logbook.occasions).where.not(recipe: nil).exists?
    assert_empty Recipe.published.where(drink: logbook.drinks)

    assert_equal logbook, DemoLogbook.reset!
    assert_equal DemoLogbook::RECIPES.size, logbook.recipes.count
  end

  test "stocks a home bar that can make some recipes and suggests what to buy" do
    logbook = DemoLogbook.reset!
    home_bar = HomeBar.new(logbook)

    assert_includes home_bar.makeable.map(&:title), "Daiquiri"
    assert_equal [ "Campari", "cream of coconut" ], home_bar.buy_next.map { |purchase| purchase.ingredient.name }.sort
    assert_equal %i[ fresh past_it use_soon ], logbook.ingredients.syrup.flat_map(&:bottles).map(&:freshness).uniq.sort
    assert logbook.ingredients.find_by!(name: "lime juice").on_hand?
    assert Bottle.finished.joins(:ingredient).where(ingredients: { logbook: logbook }).exists?

    assert_equal logbook, DemoLogbook.reset!
    assert_equal DemoLogbook::BOTTLES.size, Bottle.joins(:ingredient).where(ingredients: { logbook: logbook }).count
  end

  test "has a wishlist of bars and drinks we haven't had" do
    logbook = DemoLogbook.reset!
    assert_equal DemoLogbook::WISHLIST[:places].keys, logbook.places.wanted.pluck(:name)
    assert_equal DemoLogbook::WISHLIST[:drinks].keys.sort, logbook.drinks.wanted.pluck(:name).sort
    assert_empty logbook.drinks.wanted.joins(:tastings)
  end

  test "pins its bars on the map, but not the home" do
    logbook = DemoLogbook.reset!
    assert_equal DemoLogbook::LOCATIONS.keys.sort, logbook.places.located.pluck(:name).sort
    assert_not logbook.places.home.located.exists?
  end

  test "dates are counted back from today" do
    logbook = DemoLogbook.reset!
    assert_equal Date.current - 3, logbook.occasions.maximum(:occurred_on)
  end

  test "resetting replaces what visitors changed" do
    logbook = DemoLogbook.reset!
    logbook.places.create!(name: "A visitor's bar")
    logbook.occasions.first.update!(notes: "Changed by a visitor")
    logbook.users.create!(name: "Visitor", email_address: "visitor@example.com", password: "password")

    assert_equal logbook, DemoLogbook.reset!
    assert_not logbook.places.exists?(name: "A visitor's bar")
    assert_not logbook.occasions.exists?(notes: "Changed by a visitor")
    assert_equal [ DemoLogbook.user ], logbook.users.to_a
    assert_equal DemoLogbook::OCCASIONS.size, logbook.occasions.count
  end

  test "keeps the same demo user, so it stays signed in" do
    DemoLogbook.reset!
    user = DemoLogbook.user

    DemoLogbook.reset!
    assert_equal user, DemoLogbook.user
  end

  test "leaves other logbooks alone" do
    assert_no_difference([ "logbooks(:family).occasions.count", "logbooks(:family).people.count", "logbooks(:family).drinks.count" ]) do
      DemoLogbook.reset!
      DemoLogbook.reset!
    end
  end

  test "signs out visitors who started more than a day ago" do
    DemoLogbook.reset!
    old = DemoLogbook.user.sessions.create!(created_at: 25.hours.ago)
    recent = DemoLogbook.user.sessions.create!(created_at: 1.hour.ago)

    DemoLogbook.reset!

    assert_not Session.exists?(old.id)
    assert Session.exists?(recent.id)
  end
end
