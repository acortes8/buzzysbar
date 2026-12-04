require "test_helper"

class RecipeTest < ActiveSupport::TestCase
  include ActionDispatch::TestProcess::FixtureFile

  test "requires a title, drink, ingredients and instructions" do
    recipe = Recipe.new
    assert recipe.invalid?
    assert recipe.errors[:title].any?
    assert_includes recipe.errors[:drink], "can't be blank"
    assert_includes recipe.errors[:recipe_ingredients], "can't be blank"
    assert recipe.errors[:instruction_section].any?
  end

  test "a photo and description are optional" do
    recipe = drinks(:saturn).recipes.new(title: "Saturn", ingredient_section: "Gin", instruction_section: "Blend")
    assert recipe.valid?
  end

  test "titles are unique per drink" do
    recipe = drinks(:mai_tai).recipes.new(title: recipes(:mai_tai).title)
    assert recipe.invalid?
    assert_equal [ I18n.translate("errors.messages.taken") ], recipe.errors[:title]

    assert drinks(:saturn).recipes.new(title: recipes(:mai_tai).title, ingredient_section: "Rum", instruction_section: "Shake").valid?
  end

  test "belongs to its drink's logbook" do
    assert_equal logbooks(:family), recipes(:mai_tai).logbook
    assert_equal [ recipes(:mai_tai), recipes(:mai_tai_from_book) ], logbooks(:family).recipes.order(:title).to_a
  end

  test "accepts a HEIC featured image" do
    recipe = recipes(:mai_tai)
    recipe.featured_image.attach(fixture_file_upload("drink.heic", "image/heic"))
    recipe.valid?
    assert_empty recipe.errors[:featured_image]
  end

  test "rejects a featured image that isn't an image" do
    recipe = recipes(:mai_tai)
    recipe.featured_image.attach(fixture_file_upload("notes.txt", "text/plain"))
    assert_not recipe.valid?
    assert_includes recipe.errors[:featured_image], "must be a JPEG, PNG, GIF, WebP, or HEIC image"
  end

  test "a book source needs a book from the same logbook" do
    recipe = recipes(:mai_tai)
    recipe.source = "book"
    assert_not recipe.valid?
    assert_includes recipe.errors[:book], "can't be blank"

    recipe.book = books(:neighbors_book)
    assert_not recipe.valid?
    assert_includes recipe.errors[:book], "must be in the same logbook"
  end

  test "a bartender or bar source needs a credit" do
    recipe = recipes(:mai_tai)
    recipe.published = false
    recipe.source = "bartender"
    assert_not recipe.valid?
    assert_includes recipe.errors[:credit], "can't be blank"

    recipe.credit = "  Martin   Cate "
    assert recipe.valid?
    assert_equal "Martin Cate", recipe.credit
  end

  test "the page must be a positive number" do
    recipe = recipes(:mai_tai_from_book)
    recipe.page = 0
    assert_not recipe.valid?
  end

  test "drops details that don't match the source" do
    recipe = recipes(:mai_tai_from_book)
    recipe.update!(source: "bar", credit: "Smuggler's Cove")
    assert_nil recipe.book
    assert_nil recipe.page
    assert_equal "Smuggler's Cove", recipe.credit
  end

  test "recipes from books can't be published" do
    recipe = recipes(:mai_tai_from_book)
    recipe.published = true
    assert_not recipe.valid?
    assert_includes recipe.errors[:published], "needs a source that isn't a book"
  end

  test "recipes without a source can't be published" do
    recipe = recipes(:mai_tai)
    recipe.source = nil
    assert_not recipe.valid?
    assert_includes recipe.errors[:published], "needs a source that isn't a book"
  end

  test "published never includes a recipe from a book" do
    recipes(:mai_tai_from_book).update_column(:published, true)
    assert_equal [ recipes(:mai_tai) ], Recipe.published.to_a
  end

  test "a riff is based on another recipe" do
    assert_equal recipes(:mai_tai_from_book), recipes(:mai_tai).based_on
    assert_equal [ recipes(:mai_tai) ], recipes(:mai_tai_from_book).riffs
  end

  test "can't be based on itself or one of its riffs" do
    original = recipes(:mai_tai_from_book)
    original.based_on = original
    assert original.invalid?
    assert_includes original.errors[:based_on], "can't be this recipe or one of its riffs"

    original.based_on = recipes(:mai_tai)
    assert original.invalid?
    assert_includes original.errors[:based_on], "can't be this recipe or one of its riffs"
  end

  test "can't be based on another logbook's recipe" do
    recipe = recipes(:mai_tai)
    recipe.based_on = recipes(:pearl_diver)
    assert recipe.invalid?
    assert_includes recipe.errors[:based_on], "must be in the same logbook"
  end

  test "deleting the original keeps its riffs" do
    recipes(:mai_tai_from_book).destroy!
    assert_nil recipes(:mai_tai).reload.based_on
  end

  test "ingredient lines find the recipe's logbook's ingredients by name, or add them with a guessed kind" do
    recipe = drinks(:saturn).recipes.create!(title: "Saturn", instruction_section: "Blend", recipe_ingredients_attributes: [
      { quantity: "1 1/4", unit: "oz", ingredient_name: " ORGEAT " },
      { quantity: "1/2", unit: "oz", ingredient_name: "Lemon juice", note: "freshly squeezed" },
      { quantity: "1/4", unit: "oz", ingredient_name: "lemon JUICE" },
      { ingredient_name: "Orange twist", garnish: "1" },
      { quantity: "", unit: "", ingredient_name: "", note: "" }
    ])

    lines = recipe.recipe_ingredients.reload
    assert_equal [ "1 1/4 oz Orgeat", "1/2 oz Lemon juice, freshly squeezed", "1/4 oz Lemon juice", "Orange twist" ], lines.map(&:to_s)
    assert_equal [ 0, 1, 2, 3 ], lines.map(&:position)
    assert_equal ingredients(:orgeat), lines.first.ingredient
    assert_equal lines[1].ingredient, lines[2].ingredient
    assert_equal [ logbooks(:family), "juice" ], [ lines[1].ingredient.logbook, lines[1].ingredient.kind ]
    assert lines.last.garnish?
  end

  test "an ingredient name from another logbook adds one to this logbook" do
    recipe = drinks(:saturn).recipes.create!(title: "Saturn", instruction_section: "Blend",
      recipe_ingredients_attributes: [ { quantity: "2", unit: "oz", ingredient_name: ingredients(:neighbors_gin).name } ])
    assert_not_equal ingredients(:neighbors_gin), recipe.recipe_ingredients.first.ingredient
    assert_equal logbooks(:family), recipe.recipe_ingredients.first.ingredient.logbook
  end

  test "a line needs an ingredient and a readable amount" do
    recipe = drinks(:saturn).recipes.new(title: "Saturn", instruction_section: "Blend",
      recipe_ingredients_attributes: [ { quantity: "a splash", ingredient_name: "" } ])
    assert recipe.invalid?
    assert_includes recipe.errors.full_messages, "Ingredient can't be blank"
    assert_includes recipe.errors.full_messages, "Amount should be a number like 2, 1 1/2 or 0.75"
  end

  test "removing every line leaves a recipe without ingredients" do
    recipe = recipes(:mai_tai)
    recipe.ingredient_section = nil
    recipe.recipe_ingredients_attributes = recipe.recipe_ingredients.map { |line| { id: line.id, _destroy: "1" } }
    assert recipe.invalid?
    assert_includes recipe.errors[:recipe_ingredients], "can't be blank"
  end

  test "builds unsaved lines from the old rich-text ingredients" do
    recipe = recipes(:mai_tai_from_book)
    recipe.update!(ingredient_section: "<ul><li>2 ounces aged rum</li><li>1/2 ounce orgeat, homemade</li><li>Garnish: mint sprig</li></ul>")
    recipe.build_ingredient_lines_from_section

    assert_equal [ "2 oz aged rum", "1/2 oz orgeat, homemade", "mint sprig" ], recipe.recipe_ingredients.map(&:to_s)
    assert_equal [ false, false, true ], recipe.recipe_ingredients.map(&:garnish?)
    assert recipe.recipe_ingredients.all?(&:new_record?)
  end

  test "deleting a recipe deletes its lines but not their ingredients" do
    recipes(:mai_tai).destroy!
    assert_not RecipeIngredient.exists?(recipe_id: recipes(:mai_tai).id)
    assert Ingredient.exists?(ingredients(:mint).id)
  end
end
