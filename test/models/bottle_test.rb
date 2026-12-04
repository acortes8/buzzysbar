require "test_helper"

class BottleTest < ActiveSupport::TestCase
  test "requires an ingredient" do
    bottle = Bottle.new(name: "Smith & Cross")
    assert_not bottle.valid?
    assert_includes bottle.errors[:ingredient], "can't be blank"
  end

  test "doesn't need a name, and goes by its ingredient without one" do
    bottle = ingredients(:orgeat).bottles.new(name: "  ")
    assert bottle.valid?
    assert_nil bottle.name
    assert_equal "Orgeat", bottle.display_name
  end

  test "can't be finished in the future" do
    bottle = bottles(:appleton)
    bottle.finished_on = Date.current.tomorrow
    assert_not bottle.valid?
    assert_includes bottle.errors[:finished_on], "can't be in the future"
  end

  test "open and finished bottles" do
    assert_includes Bottle.open, bottles(:appleton)
    assert_not_includes Bottle.open, bottles(:finished_appleton)
    assert_equal [ bottles(:finished_appleton) ], Bottle.finished.to_a
  end

  test "something homemade is fresh, then use soon in the last quarter of its life, then past it" do
    bottle = bottles(:orgeat)
    assert_equal bottle.made_on + 14, bottle.use_by
    assert_equal :fresh, bottle.freshness

    bottle.made_on = Date.current - 11
    assert_equal :use_soon, bottle.freshness
    bottle.made_on = Date.current - 14
    assert_equal :use_soon, bottle.freshness
    bottle.made_on = Date.current - 15
    assert_equal :past_it, bottle.freshness
    assert bottle.past_it?
  end

  test "freshness is unknown without a made-on date or how long it keeps" do
    assert_nil bottles(:appleton).freshness

    bottle = bottles(:orgeat)
    bottle.ingredient.keeps_for_days = nil
    assert_nil bottle.use_by
    assert_nil bottle.freshness
  end

  test "can't be made in the future" do
    bottle = bottles(:orgeat)
    bottle.made_on = Date.current.tomorrow
    assert_not bottle.valid?
    assert_includes bottle.errors[:made_on], "can't be in the future"
  end
end
