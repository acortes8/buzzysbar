require "test_helper"

class IngredientsControllerTest < ActionDispatch::IntegrationTest
  setup do
    login_as users(:one)
  end

  test "should get edit" do
    get edit_ingredient_url(ingredients(:orgeat))
    assert_response :success
  end

  test "should update ingredient" do
    patch ingredient_url(ingredients(:orgeat)), params: { ingredient: { name: "Orgeat (almond syrup)", kind: "syrup", keeps_for_days: "10" } }
    assert_redirected_to home_bar_url(anchor: dom_id(ingredients(:orgeat)))
    assert_equal [ "Orgeat (almond syrup)", 10 ], ingredients(:orgeat).reload.values_at(:name, :keeps_for_days)
  end

  test "should destroy an ingredient without bottles" do
    ingredient = logbooks(:family).ingredients.create!(name: "Falernum")
    assert_difference("Ingredient.count", -1) do
      delete ingredient_url(ingredient)
    end
    assert_redirected_to home_bar_url
  end

  test "should not destroy an ingredient with bottles" do
    assert_no_difference("Ingredient.count") do
      delete ingredient_url(ingredients(:orgeat))
    end
    assert_redirected_to edit_ingredient_url(ingredients(:orgeat))
    assert_equal "Can't be deleted while it has bottles", flash[:alert]
  end

  test "should mark an ingredient always on hand" do
    patch ingredient_url(ingredients(:mint)), params: { ingredient: { on_hand: true } }
    assert ingredients(:mint).reload.on_hand?
  end
end
