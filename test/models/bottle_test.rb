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
end
