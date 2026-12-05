require "application_system_test_case"

# The list of names we already have, shown under a field as it's typed in
# (autocomplete_controller.js). Events are dispatched through the DOM, like the
# other helpers here, since native input is unreliable in headless Chrome.
class NameSuggestionsTest < ApplicationSystemTestCase
  setup do
    sign_in_as users(:one)
  end

  test "picking a drink while logging" do
    visit new_log_url
    assert_no_selector "#drink_log_drink_name[list]"

    enter "drink_log_drink_name", with: "tai"
    within("#drink_log_drink_name-suggestions") { assert_selector "[role=option]", text: "Mai Tai" }
    pick "Mai Tai"
    assert_equal "Mai Tai", find_field("drink_log_drink_name").value
    assert_no_selector "#drink_log_drink_name-suggestions", visible: true

    enter "drink_log_place_name", with: "tiki"
    pick "The Tiki Hut"
    press "Log it"
    assert_text "Mai Tai logged at The Tiki Hut"
  end

  test "choosing an ingredient with the keyboard, words starting with what was typed first" do
    visit new_bottle_url
    enter "bottle_ingredient_name", with: "or"
    assert_equal [ "Orange curaçao", "Orgeat" ], all("#bottle_ingredient_name-suggestions [role=option]").map(&:text)

    key "bottle_ingredient_name", "ArrowDown"
    key "bottle_ingredient_name", "ArrowDown"
    key "bottle_ingredient_name", "Enter"
    assert_equal "Orgeat", find_field("bottle_ingredient_name").value
  end

  test "a new ingredient row on the recipe form suggests ingredients too" do
    visit new_recipe_url
    press "Add ingredient"
    field = all("input[aria-label=Ingredient]").last
    field.execute_script("this.value = 'mint'; this.dispatchEvent(new Event('input', { bubbles: true }))")
    assert_selector "[role=option]", text: "Mint sprig"
  end

  private
    def pick(name)
      find("[role=option]", text: name, exact_text: true).execute_script("this.dispatchEvent(new PointerEvent('pointerdown', { bubbles: true, cancelable: true }))")
    end

    def key(field, name)
      find_field(field).execute_script("this.dispatchEvent(new KeyboardEvent('keydown', { key: arguments[0], bubbles: true, cancelable: true }))", name)
    end
end
