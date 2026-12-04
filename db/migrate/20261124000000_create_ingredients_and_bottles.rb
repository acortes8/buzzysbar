class CreateIngredientsAndBottles < ActiveRecord::Migration[8.1]
  def change
    create_table :ingredients do |t|
      t.references :logbook, null: false, foreign_key: true, index: false
      t.string :name, null: false
      t.string :kind, null: false, default: "other"
      t.timestamps
    end
    add_index :ingredients, "logbook_id, lower(name)", unique: true, name: "index_ingredients_on_logbook_id_and_lower_name"

    create_table :bottles do |t|
      t.references :ingredient, null: false, foreign_key: true
      t.string :name
      t.date :finished_on
      t.timestamps
    end
  end
end
