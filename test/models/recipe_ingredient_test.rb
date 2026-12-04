require "test_helper"

class RecipeIngredientTest < ActiveSupport::TestCase
  test "reads amounts, units, ingredients and notes from a line" do
    {
      "1 1/4 ounces gin" => { quantity: "1 1/4", unit: "oz", ingredient_name: "gin", note: nil, garnish: false },
      "1/2 ounce lemon juice, freshly squeezed" => { quantity: "1/2", unit: "oz", ingredient_name: "lemon juice", note: "freshly squeezed", garnish: false },
      "1/2 ounce passion fruit syrup*" => { quantity: "1/2", unit: "oz", ingredient_name: "passion fruit syrup", note: "*", garnish: false },
      "2 dashes Angostura bitters" => { quantity: "2", unit: "dash", ingredient_name: "Angostura bitters", note: nil, garnish: false },
      "1 bar spoon of maraschino" => { quantity: "1", unit: "barspoon", ingredient_name: "maraschino", note: nil, garnish: false },
      "1½ oz rum" => { quantity: "1 1/2", unit: "oz", ingredient_name: "rum", note: nil, garnish: false },
      "1 egg white" => { quantity: "1", unit: nil, ingredient_name: "egg white", note: nil, garnish: false },
      "Garnish: orange twist" => { quantity: nil, unit: nil, ingredient_name: "orange twist", note: nil, garnish: true },
      "a splash of soda" => { quantity: nil, unit: nil, ingredient_name: "a splash of soda", note: nil, garnish: false }
    }.each do |line, attributes|
      assert_equal attributes, RecipeIngredient.parse(line), line
    end
  end

  test "reads amounts as numbers" do
    assert_equal 5/4r, RecipeIngredient.parse_amount("1 1/4")
    assert_equal 1/2r, RecipeIngredient.parse_amount("½")
    assert_equal 3/4r, RecipeIngredient.parse_amount("0.75")
    assert_nil RecipeIngredient.parse_amount("a splash")
    assert_nil RecipeIngredient.parse_amount("1/0")
  end

  test "shows amounts as fractions when it can" do
    assert_equal "1 1/4", RecipeIngredient.format_amount(BigDecimal("1.25"))
    assert_equal "1/3", RecipeIngredient.format_amount(BigDecimal("0.333"))
    assert_equal "2", RecipeIngredient.format_amount(BigDecimal("2"))
    assert_equal "0.6", RecipeIngredient.format_amount(BigDecimal("0.6"))
  end

  test "an unreadable amount is invalid" do
    line = recipe_ingredients(:mai_tai_rum)
    line.quantity = "a splash"
    assert line.invalid?
    assert_includes line.errors[:quantity], "should be a number like 2, 1 1/2 or 0.75"
  end

  test "rejects an unknown unit" do
    line = recipe_ingredients(:mai_tai_rum)
    line.unit = "jigger"
    assert line.invalid?
  end

  test "spells the unit for the amount" do
    line = recipe_ingredients(:mai_tai_rum)
    assert_equal "2 oz Aged Jamaican rum", line.to_s

    line.assign_attributes(quantity: "1", unit: "dash")
    assert_equal "1 dash", line.measure
    line.quantity = "3"
    assert_equal "3 dashes", line.measure
  end

  test "describes the ingredient with its note" do
    assert_equal "Orgeat, homemade", recipe_ingredients(:mai_tai_orgeat).description
    assert_equal "Mint sprig", recipe_ingredients(:mai_tai_mint).to_s
  end

  test "can't use another logbook's ingredient" do
    line = recipe_ingredients(:mai_tai_rum)
    line.ingredient = ingredients(:neighbors_gin)
    assert line.invalid?
    assert_includes line.errors[:ingredient], "must be in the same logbook"
  end
end
