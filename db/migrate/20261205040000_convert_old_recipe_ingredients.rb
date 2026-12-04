# Recipes from before ingredient lines kept their ingredients as rich text.
# This reads each item of that text into a line, the same way the recipe form
# reads a typed line ("1 1/4 ounces gin, chilled"). The old text stays in
# action_text_rich_texts for now, in case a line needs checking against it.
class ConvertOldRecipeIngredients < ActiveRecord::Migration[8.1]
  def up
    Recipe.where.missing(:recipe_ingredients).find_each do |recipe|
      text = ActionText::RichText.find_by(record: recipe, name: "ingredient_section")
      next unless text

      text.to_plain_text.lines.map { |line| line.sub(/\A\s*(•|\d+\.)\s*/, "").strip }.compact_blank.each do |line|
        recipe.recipe_ingredients.build(RecipeIngredient.parse(line))
      end
      recipe.save!
    end
  end

  # The lines are kept: they're a recipe's ingredients now.
  def down
  end
end
