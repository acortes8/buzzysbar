# Adds a drink to the wishlist by name, creating it if it's new, or takes it
# off. Taking it off keeps the drink.
class Wishlist::DrinksController < ApplicationController
  # POST /wishlist/drinks
  def create
    attributes = params.expect(drink: [ :name, :wishlist_note ])
    drink = Current.logbook.drinks.find_or_initialize_by_name(attributes.delete(:name).to_s)
    drink.assign_attributes(attributes.merge(want_to_try: true))

    if drink.save
      redirect_to wishlist_path, notice: "#{drink.name} is on the wishlist."
    else
      redirect_to wishlist_path, alert: drink.errors.full_messages.to_sentence
    end
  end

  # DELETE /wishlist/drinks/1
  def destroy
    drink = Current.logbook.drinks.find(params.expect(:id))
    drink.update!(want_to_try: false)
    redirect_to wishlist_path, notice: "#{drink.name} is off the wishlist.", status: :see_other
  end
end
