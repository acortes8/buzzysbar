require "test_helper"

class BottlesControllerTest < ActionDispatch::IntegrationTest
  setup do
    login_as users(:one)
  end

  test "should get new, optionally for an ingredient" do
    get new_bottle_url
    assert_response :success

    get new_bottle_url(ingredient_id: ingredients(:orgeat))
    assert_select "input[name=?][value=?]", "bottle[ingredient_name]", "Orgeat"
    assert_select "input[name=?][value=?]", "bottle[made_on]", Date.current.iso8601

    get new_bottle_url(ingredient_id: ingredients(:jamaican_rum))
    assert_select "input[name=?][value]", "bottle[made_on]", count: 0
  end

  test "should add a bottle of an existing ingredient" do
    assert_difference("Bottle.count") do
      assert_no_difference("Ingredient.count") do
        post bottles_url, params: { bottle: { ingredient_name: "aged jamaican rum", ingredient_kind: "syrup", name: "Smith & Cross" } }
      end
    end

    assert_redirected_to home_bar_url
    assert_equal ingredients(:jamaican_rum), Bottle.last.ingredient
    assert ingredients(:jamaican_rum).reload.spirit?, "an existing ingredient keeps its kind"
  end

  test "should add a bottle of a new ingredient with its kind" do
    assert_difference([ "Bottle.count", "Ingredient.count" ]) do
      post bottles_url, params: { bottle: { ingredient_name: "Falernum", ingredient_kind: "liqueur", name: "" } }
    end

    ingredient = Ingredient.last
    assert_equal [ logbooks(:family), "Falernum", "liqueur" ], [ ingredient.logbook, ingredient.name, ingredient.kind ]
    assert_equal "Falernum was added.", flash[:notice]
  end

  test "should not add a bottle without an ingredient" do
    assert_no_difference("Bottle.count") do
      post bottles_url, params: { bottle: { ingredient_name: "", name: "Mystery bottle" } }
    end
    assert_response :unprocessable_entity
  end

  test "should get edit" do
    get edit_bottle_url(bottles(:appleton))
    assert_response :success
  end

  test "should record when something homemade was made" do
    post bottles_url, params: { bottle: { ingredient_name: "Orgeat", name: "", made_on: Date.current - 2 } }
    assert_equal Date.current - 2, Bottle.last.made_on
  end

  test "should mark a bottle finished" do
    patch bottle_url(bottles(:appleton)), params: { bottle: { finished_on: Date.current } }
    assert_redirected_to home_bar_url
    assert_equal Date.current, bottles(:appleton).reload.finished_on
  end

  test "should destroy bottle" do
    assert_difference("Bottle.count", -1) do
      delete bottle_url(bottles(:appleton))
    end
    assert_redirected_to home_bar_url
  end
end
