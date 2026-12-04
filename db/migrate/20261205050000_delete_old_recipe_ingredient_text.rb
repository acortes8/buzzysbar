# Recipes' old rich-text ingredients were converted into lines by
# ConvertOldRecipeIngredients, and checked. This deletes the old text.
class DeleteOldRecipeIngredientText < ActiveRecord::Migration[8.1]
  def up
    execute "DELETE FROM action_text_rich_texts WHERE record_type = 'Recipe' AND name = 'ingredient_section'"
  end

  def down
    raise ActiveRecord::IrreversibleMigration
  end
end
