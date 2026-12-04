# Bars we want to go to and drinks we want to try. They're drinks and places
# marked want_to_try; logging one takes it off.
class WishlistsController < ApplicationController
  # GET /wishlist
  def show
    @places = Current.logbook.places.wanted.order(:name)
    @drinks = Current.logbook.drinks.wanted.order(:name)
  end
end
