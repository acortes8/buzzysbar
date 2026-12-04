require "test_helper"

class WishlistsControllerTest < ActionDispatch::IntegrationTest
  setup do
    login_as users(:one)
  end

  test "lists the bars and drinks we want to try, with links to log them" do
    drinks(:saturn).update!(want_to_try: true, wishlist_note: "Heard it's great")
    places(:bar).update!(want_to_try: true)

    get wishlist_url
    assert_response :success
    assert_select "#wishlist_drinks li", text: /Saturn.*Heard it's great/m
    assert_select "#wishlist_drinks a[href=?]", new_log_path(drink_name: "Saturn")
    assert_select "#wishlist_places a[href=?]", new_log_path(place_name: places(:bar).name)
    assert_select "#wishlist_drinks li", 1
  end

  test "adds a new bar and an existing drink by name" do
    assert_difference("Place.count") do
      post wishlist_places_url, params: { place: { name: "Lost Lake", wishlist_note: "Next trip to Chicago" } }
    end
    assert_redirected_to wishlist_url
    place = logbooks(:family).places.find_by!(name: "Lost Lake")
    assert place.want_to_try? && place.bar?
    assert_equal "Next trip to Chicago", place.wishlist_note

    assert_no_difference("Drink.count") do
      post wishlist_drinks_url, params: { drink: { name: " saturn ", wishlist_note: "" } }
    end
    assert drinks(:saturn).reload.want_to_try?
  end

  test "a blank name isn't added" do
    assert_no_difference("Drink.count") do
      post wishlist_drinks_url, params: { drink: { name: " " } }
    end
    assert_redirected_to wishlist_url
    assert_equal "Name can't be blank", flash[:alert]
  end

  test "removing takes it off the wishlist but keeps it" do
    drinks(:saturn).update!(want_to_try: true)
    delete wishlist_drink_url(drinks(:saturn))
    assert_redirected_to wishlist_url
    assert_not drinks(:saturn).reload.want_to_try?
  end

  test "can't change another logbook's wishlist" do
    delete wishlist_place_url(places(:neighbors_bar))
    assert_response :not_found
  end

  test "the log form can start with a drink filled in" do
    get new_log_url(drink_name: "Saturn")
    assert_select "input[name=?][value=?]", "drink_log[drink_name]", "Saturn"
  end

  test "the wishlist is private" do
    delete session_url
    get wishlist_url
    assert_redirected_to new_session_url
  end
end
