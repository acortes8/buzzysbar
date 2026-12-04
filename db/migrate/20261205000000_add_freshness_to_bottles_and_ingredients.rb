class AddFreshnessToBottlesAndIngredients < ActiveRecord::Migration[8.1]
  def change
    add_column :bottles, :made_on, :date
    add_column :ingredients, :keeps_for_days, :integer
  end
end
