# The logbook's home bar: every ingredient we've had bottles of, grouped by
# kind, then the ones recipes call for that we've never kept.
class HomeBarsController < ApplicationController
  # GET /home_bar
  def show
    @ingredients, @other_ingredients = Current.logbook.ingredients.includes(:bottles).order(:name).partition { |ingredient| ingredient.bottles.any? }
  end

  # GET /home_bar/tonight: what we can make, what's one ingredient away, and
  # what to buy next.
  def tonight
    @home_bar = HomeBar.new(Current.logbook)
  end
end
