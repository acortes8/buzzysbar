require "test_helper"

class IngredientTest < ActiveSupport::TestCase
  test "requires a name" do
    ingredient = logbooks(:family).ingredients.new(name: "")
    assert_not ingredient.valid?
    assert_includes ingredient.errors[:name], "can't be blank"
  end

  test "names are unique per logbook regardless of case and spacing" do
    ingredient = logbooks(:family).ingredients.new(name: "  aged   JAMAICAN rum ")
    assert_not ingredient.valid?
    assert_includes ingredient.errors[:name], "has already been taken"

    assert logbooks(:neighbors).ingredients.new(name: "Aged Jamaican rum").valid?
  end

  test "rejects an unknown kind" do
    ingredient = logbooks(:family).ingredients.new(name: "Falernum", kind: "potion")
    assert_not ingredient.valid?
    assert_includes ingredient.errors[:kind], "is not included in the list"
  end

  test "finds an existing ingredient by name or builds a new one" do
    assert_equal ingredients(:orgeat), logbooks(:family).ingredients.find_or_initialize_by_name(" ORGEAT ")

    falernum = logbooks(:family).ingredients.find_or_initialize_by_name("Falernum")
    assert falernum.new_record?
    assert_equal logbooks(:family), falernum.logbook
  end

  test "can't be deleted while it has bottles" do
    assert_not ingredients(:orgeat).destroy
    assert_includes ingredients(:orgeat).errors[:base], "Can't be deleted while it has bottles"
  end

  test "can't be deleted while a recipe uses it" do
    ingredient = ingredients(:mint)
    assert_not ingredient.destroy
    assert_includes ingredient.errors[:base], "Can't be deleted while it has recipes"
  end

  test "guesses a kind from the name" do
    {
      "Aged Jamaican rum" => "spirit", "Orange curaçao" => "liqueur", "Allspice dram" => "liqueur",
      "Demerara syrup" => "syrup", "orgeat" => "syrup", "Lime juice" => "juice", "Passion fruit puree" => "juice",
      "Angostura bitters" => "bitters", "Mint sprig" => "other"
    }.each do |name, kind|
      assert_equal kind, Ingredient.guess_kind(name), name
    end
  end

  test "keeps for a whole number of days, if at all" do
    ingredient = ingredients(:orgeat)
    ingredient.keeps_for_days = 0
    assert ingredient.invalid?
    ingredient.keeps_for_days = nil
    assert ingredient.valid?
  end
end
