# The logbook's home bar: every ingredient we keep, grouped by kind, with its
# bottles.
class HomeBarsController < ApplicationController
  # GET /home_bar
  def show
    @ingredients = Current.logbook.ingredients.includes(:bottles).order(:name)
  end
end
