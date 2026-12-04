require "test_helper"

class DrinksControllerTest < ActionDispatch::IntegrationTest
  setup do
    @drink = drinks(:saturn)
    login_as users(:one)
  end

  test "should get index" do
    get drinks_url
    assert_response :success
  end

  test "should get new" do
    get new_drink_url
    assert_response :success
  end

  test "should create drink" do
    assert_difference("Drink.count") do
      post drinks_url, params: { drink: { name: "Jungle Bird" } }
    end

    assert_redirected_to drink_url(Drink.last)
  end

  test "should show drink" do
    get drink_url(@drink)
    assert_response :success
  end

  test "ranks every time we've had a drink, best first, and says who liked which best" do
    drink = drinks(:mai_tai)
    occasion = logbooks(:family).occasions.create!(place: places(:home), occurred_on: "2026-10-15", people: [ people(:one), people(:guest) ])
    better = occasion.tastings.create!(drink: drink, ratings_attributes: [ { person: people(:one), score: 5 }, { person: people(:guest), score: 4.5 } ])

    get drink_url(drink)
    assert_select "#tastings > li", 2
    assert_select "#tastings > li:first-child ##{dom_id(better)}"
    assert_select "#tastings > li:first-child h3", /\A1\./
    assert_select "#favorites li", 2
    assert_select "#favorites li", text: /One:\s*Home/

    get drink_url(drink, sort: "date")
    assert_select "#tastings > li:first-child ##{dom_id(better)}"
    assert_select "#tastings > li:last-child ##{dom_id(tastings(:mai_tai_at_tiki_night))}"
    assert_select "#tastings h3", text: /\A\d\./, count: 0
  end

  test "a drink tried once has no favorites or sorting" do
    get drink_url(drinks(:mai_tai))
    assert_select "#favorites", count: 0
    assert_select "a", text: "newest first", count: 0
  end

  test "should get edit" do
    get edit_drink_url(@drink)
    assert_response :success
  end

  test "should update drink" do
    patch drink_url(@drink), params: { drink: { description: "Updated" } }
    assert_redirected_to drink_url(@drink)
  end

  test "should destroy drink" do
    assert_difference("Drink.count", -1) do
      delete drink_url(drinks(:saturn))
    end

    assert_redirected_to drinks_url
  end

  test "should not destroy drink with tastings" do
    assert_no_difference("Drink.count") do
      delete drink_url(drinks(:mai_tai))
    end

    assert_redirected_to drink_url(drinks(:mai_tai))
    assert_equal "Can't be deleted while it has tastings", flash[:alert]
  end

  test "should publish drink" do
    patch drink_url(@drink), params: { drink: { published: "1" } }
    assert @drink.reload.published?

    get drink_url(@drink)
    assert_select "a[href=?]", ranking_path(@drink)
  end

  test "demo visitors can't publish drinks" do
    post demo_url
    drink = DemoLogbook.user.logbook.drinks.first

    get edit_drink_url(drink)
    assert_select "input[name=?]", "drink[published]", count: 0

    patch drink_url(drink), params: { drink: { published: "1" } }
    assert_not drink.reload.published?
  end
end
