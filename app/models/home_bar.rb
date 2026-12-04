# What a logbook's home bar can make. An ingredient is in stock when it's
# always on hand (like lime juice) or has an open bottle that isn't past it.
# Garnishes never count, and recipes from before ingredient lines are left
# out, since we can't tell what they need.
class HomeBar
  # A recipe and the ingredients it needs that we don't have.
  Suggestion = Data.define(:recipe, :missing)
  # An ingredient to buy and the recipes it would let us make.
  Purchase = Data.define(:ingredient, :recipes)

  attr_reader :logbook

  def initialize(logbook)
    @logbook = logbook
  end

  # Recipes we have everything for, by title.
  def makeable
    suggestions.select { |suggestion| suggestion.missing.none? }.map(&:recipe)
  end

  # Recipes missing just one ingredient.
  def missing_one
    suggestions.select { |suggestion| suggestion.missing.one? }
  end

  # The ingredients that would each make the most recipes ready, most first.
  def buy_next(limit: 5)
    missing_one.group_by { |suggestion| suggestion.missing.first }
      .map { |ingredient, suggestions| Purchase.new(ingredient:, recipes: suggestions.map(&:recipe)) }
      .sort_by { |purchase| [ -purchase.recipes.size, purchase.ingredient.name.downcase ] }
      .first(limit)
  end

  # How many recipes we can't judge yet, because they have no ingredient lines.
  def recipes_without_lines_count
    recipes.count { |recipe| recipe.recipe_ingredients.none? }
  end

  def in_stock?(ingredient)
    ingredient.on_hand? || ingredient.bottles.any? { |bottle| !bottle.finished? && !bottle.past_it? }
  end

  private
    def suggestions
      @suggestions ||= recipes.filter_map do |recipe|
        needed = recipe.recipe_ingredients.reject(&:garnish?).map(&:ingredient).uniq
        Suggestion.new(recipe:, missing: needed.reject { |ingredient| in_stock?(ingredient) }) if needed.any?
      end
    end

    def recipes
      @recipes ||= logbook.recipes.includes(:drink, recipe_ingredients: { ingredient: :bottles }).order(:title).to_a
    end
end
