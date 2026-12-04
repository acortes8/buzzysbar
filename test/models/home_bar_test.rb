require "test_helper"

class HomeBarTest < ActiveSupport::TestCase
  setup do
    @home_bar = HomeBar.new(logbooks(:family))
  end

  # The Mai Tai needs aged Jamaican rum (an open bottle) and orgeat (a fresh
  # homemade one); its mint is a garnish.
  test "a recipe with everything in stock is makeable, garnishes aside" do
    assert_equal [ recipes(:mai_tai) ], @home_bar.makeable
    assert_empty @home_bar.missing_one
  end

  test "a finished or past-it bottle doesn't count" do
    bottles(:orgeat).update!(made_on: Date.current - 20)
    assert_empty HomeBar.new(logbooks(:family)).makeable

    bottles(:orgeat).update!(made_on: Date.current, finished_on: Date.current)
    assert_empty HomeBar.new(logbooks(:family)).makeable
  end

  test "an ingredient always on hand counts without a bottle" do
    bottles(:orgeat).destroy!
    ingredients(:orgeat).update!(on_hand: true)
    assert_equal [ recipes(:mai_tai) ], HomeBar.new(logbooks(:family)).makeable
  end

  test "suggests what to buy to make the most recipes" do
    bottles(:appleton).destroy!
    lime = logbooks(:family).ingredients.create!(name: "Lime juice", kind: "juice")
    daiquiri = drinks(:saturn).recipes.create!(title: "Rum Sour", instruction_section: "Shake",
      recipe_ingredients_attributes: [ { quantity: "2", unit: "oz", ingredient_name: "Aged Jamaican rum" }, { quantity: "1", unit: "oz", ingredient_name: "Lime juice" } ])
    home_bar = HomeBar.new(logbooks(:family))

    assert_empty home_bar.makeable
    assert_equal [ [ recipes(:mai_tai), [ ingredients(:jamaican_rum) ] ] ], home_bar.missing_one.map { |suggestion| [ suggestion.recipe, suggestion.missing ] }

    purchase = home_bar.buy_next.first
    assert_equal ingredients(:jamaican_rum), purchase.ingredient
    assert_equal [ recipes(:mai_tai) ], purchase.recipes

    lime.update!(on_hand: true)
    purchase = HomeBar.new(logbooks(:family)).buy_next.first
    assert_equal [ recipes(:mai_tai), daiquiri ], purchase.recipes
  end

  test "leaves out recipes from before ingredient lines" do
    assert_equal 1, @home_bar.recipes_without_lines_count
    assert_not_includes @home_bar.makeable, recipes(:mai_tai_from_book)
  end
end
