class AddOnHandToIngredients < ActiveRecord::Migration[8.1]
  def change
    add_column :ingredients, :on_hand, :boolean, null: false, default: false
  end
end
