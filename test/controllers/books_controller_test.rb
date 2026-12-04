require "test_helper"

class BooksControllerTest < ActionDispatch::IntegrationTest
  setup do
    @book = books(:smugglers_cove)
    login_as users(:one)
  end

  test "should get index" do
    get books_url
    assert_response :success
    assert_select "#books a", text: "Smuggler's Cove"
    assert_select "#books a", text: books(:neighbors_book).title, count: 0
  end

  test "should show book with the recipes we haven't made yet first" do
    get book_url(@book)
    assert_response :success
    assert_select "#untried_recipes a[href=?]", recipe_path(recipes(:mai_tai_from_book))
    assert_select "#tried_recipes", count: 0

    tastings(:mai_tai_at_tiki_night).update!(recipe: recipes(:mai_tai_from_book))
    get book_url(@book)
    assert_select "#untried_recipes", count: 0
    assert_select "#tried_recipes li", text: /Smuggler's Cove Mai Tai.*page 112 · made 1 time/m
  end

  test "the index says how many of a book's recipes we've made" do
    get books_url
    assert_select "#books li", text: /1 recipe, 0 made/
  end

  test "should update book" do
    patch book_url(@book), params: { book: { author: "Martin and Rebecca Cate" } }
    assert_redirected_to book_url(@book)
    assert_equal "Martin and Rebecca Cate", @book.reload.author
  end

  test "should not destroy a book with recipes" do
    assert_no_difference("Book.count") do
      delete book_url(@book)
    end
    assert_redirected_to book_url(@book)
  end

  test "should destroy a book without recipes" do
    book = logbooks(:family).books.create!(title: "Unused")
    assert_difference("Book.count", -1) do
      delete book_url(book)
    end
    assert_redirected_to books_url
  end

  test "books are private" do
    delete session_url
    get books_url
    assert_redirected_to new_session_url
  end
end
