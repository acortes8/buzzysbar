require "test_helper"
require Rails.root.join("db/migrate/20261205040000_convert_old_recipe_ingredients")

class ConvertOldRecipeIngredientsTest < ActiveSupport::TestCase
  test "reads old rich-text ingredients into lines" do
    recipe = recipes(:mai_tai_from_book)
    recipe.recipe_ingredients.delete_all
    ActionText::RichText.create!(record: recipe, name: "ingredient_section",
      body: "<ul><li>2 ounces aged Jamaican rum</li><li>1/2 ounce orgeat, homemade</li><li>Garnish: mint sprig</li></ul>")

    quietly { ConvertOldRecipeIngredients.new.up }

    assert_equal [ "2 oz Aged Jamaican rum", "1/2 oz Orgeat, homemade", "Mint sprig" ], recipe.recipe_ingredients.reload.map(&:to_s)
    assert_equal [ false, false, true ], recipe.recipe_ingredients.map(&:garnish?)
    assert_equal ingredients(:jamaican_rum), recipe.recipe_ingredients.first.ingredient
  end

  test "leaves recipes that already have lines alone" do
    ActionText::RichText.create!(record: recipes(:mai_tai), name: "ingredient_section", body: "<p>1 ounce gin</p>")
    assert_no_difference("RecipeIngredient.count") { quietly { ConvertOldRecipeIngredients.new.up } }
  end

  private
    def quietly(&)
      ActiveRecord::Migration.suppress_messages(&)
    end
end
