# The logbook's home bar: every ingredient we've had bottles of, grouped by
# kind, then the ones recipes call for that we've never kept.
class HomeBarsController < ApplicationController
  # GET /home_bar
  def show
    @ingredients, @other_ingredients = Current.logbook.ingredients.includes(:bottles).order(:name).partition { |ingredient| ingredient.bottles.any? }
  end
end
