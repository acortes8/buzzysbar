class AddWishlistToDrinksAndPlaces < ActiveRecord::Migration[8.1]
  def change
    add_column :drinks, :want_to_try, :boolean, default: false, null: false
    add_column :drinks, :wishlist_note, :string
    add_column :places, :want_to_try, :boolean, default: false, null: false
    add_column :places, :wishlist_note, :string
  end
end
