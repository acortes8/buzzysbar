require "test_helper"

class HomeBarsControllerTest < ActionDispatch::IntegrationTest
  setup do
    login_as users(:one)
  end

  test "lists ingredients by kind with their open bottles" do
    get home_bar_url
    assert_response :success

    assert_select "h2", text: "Spirits"
    assert_select "h2", text: "Syrups"
    assert_select "##{dom_id(ingredients(:jamaican_rum))}" do
      assert_select "h3", text: "Aged Jamaican rum"
      assert_select "##{dom_id(bottles(:appleton))}", text: /Appleton Estate 12/
      assert_select "##{dom_id(bottles(:finished_appleton))}", count: 0
      assert_select "p", text: "1 bottle finished"
    end
  end

  test "shows how fresh homemade bottles are" do
    get home_bar_url
    assert_select "##{dom_id(bottles(:orgeat))}", text: /Homemade/
    assert_select "##{dom_id(bottles(:orgeat))} .tag", "Fresh"

    bottles(:orgeat).update!(made_on: Date.current - 20)
    get home_bar_url
    assert_select "##{dom_id(bottles(:orgeat))} .tag", "Past it"
  end

  test "says when an ingredient has no open bottles" do
    bottles(:orgeat).update!(finished_on: Date.current)
    get home_bar_url
    assert_select "##{dom_id(ingredients(:orgeat))} p", text: "None open"
  end

  test "lists ingredients only recipes use separately" do
    get home_bar_url
    assert_select "##{dom_id(ingredients(:mint))}", count: 0
    assert_select "#other_ingredients a[href=?]", edit_ingredient_path(ingredients(:mint)), text: "Mint sprig"
  end

  test "requires login" do
    delete session_url
    get home_bar_url
    assert_redirected_to new_session_url
  end
end
