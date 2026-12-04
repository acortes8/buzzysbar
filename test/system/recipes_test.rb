require "application_system_test_case"

class RecipesTest < ApplicationSystemTestCase
  setup do
    @recipe = recipes(:mai_tai)
  end

  test "should browse recipes" do
    sign_in_as users(:one)
    visit recipes_url
    assert_text @recipe.title

    visit recipe_url(@recipe)
    assert_selector "h1", text: @recipe.title
  end

  test "should create recipe for a new drink" do
    sign_in_as users(:one)
    visit new_recipe_url

    enter "Title", with: "Jungle Bird"
    enter "Drink", with: "Jungle Bird"
    within all("[data-ingredient-line]")[0] do
      enter "Amount", with: "1 1/2"
      find("[aria-label=Unit] option[value=oz]").select_option
      enter "Ingredient", with: "Blackstrap rum"
    end
    within all("[data-ingredient-line]")[1] do
      enter "Amount", with: "3/4"
      find("[aria-label=Unit] option[value=oz]").select_option
      enter "Ingredient", with: "Campari"
    end
    find("trix-editor#recipe_instruction_section").execute_script("this.editor.insertString(arguments[0])", "Shake with ice")
    press "Create Recipe"

    assert_text "Recipe was successfully created"
    assert_text "A recipe for Jungle Bird"
    assert_selector "li", text: "1 1/2 oz Blackstrap rum"
    assert_selector "li", text: "3/4 oz Campari"
  end

  test "adds and removes ingredient lines" do
    sign_in_as users(:one)
    visit edit_recipe_url(@recipe)
    assert_selector "[data-ingredient-line]", count: 3

    press "Add ingredient"
    assert_selector "[data-ingredient-line]", count: 4
    within all("[data-ingredient-line]").last do
      enter "Amount", with: "1/2"
      enter "Ingredient", with: "Orange curaçao"
    end
    within all("[data-ingredient-line]")[1] do
      press "Remove"
    end
    assert_selector "[data-ingredient-line]", count: 3
    press "Update Recipe"

    assert_text "Recipe was successfully updated"
    assert_selector "li", text: "1/2 Orange curaçao"
    assert_no_text "Orgeat"
  end

  test "should update recipe" do
    sign_in_as users(:one)
    visit recipe_url(@recipe)
    press "Edit"

    enter "Title", with: "Mai Tai (1944)"
    press "Update Recipe"

    assert_text "Recipe was successfully updated"
    assert_text "Mai Tai (1944)"
  end

  test "should destroy recipe" do
    sign_in_as users(:one)
    visit recipe_url(@recipe)
    accept_confirm_dialog("Delete this recipe?") { press "Delete" }

    assert_text "Recipe was successfully destroyed"
    assert_no_selector "h1", exact_text: @recipe.title
  end

  test "shows only the source fields that apply" do
    sign_in_as users(:one)
    visit edit_recipe_url(@recipe)

    assert_no_field "Book"
    select "A book", from: "Where it's from"
    assert_field "Book"
    assert_no_field "Bartender or bar"

    select "A bartender", from: "Where it's from"
    assert_field "Bartender or bar"
    assert_no_field "Book"
  end
end
