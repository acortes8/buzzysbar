# Adds a bar to the wishlist by name, creating it if it's new, or takes it
# off. Taking it off keeps the place.
class Wishlist::PlacesController < ApplicationController
  # POST /wishlist/places
  def create
    attributes = params.expect(place: [ :name, :wishlist_note ])
    place = Current.logbook.places.find_or_initialize_by_name(attributes.delete(:name).to_s)
    place.assign_attributes(attributes.merge(want_to_try: true))

    if place.save
      redirect_to wishlist_path, notice: "#{place.name} is on the wishlist."
    else
      redirect_to wishlist_path, alert: place.errors.full_messages.to_sentence
    end
  end

  # DELETE /wishlist/places/1
  def destroy
    place = Current.logbook.places.find(params.expect(:id))
    place.update!(want_to_try: false)
    redirect_to wishlist_path, notice: "#{place.name} is off the wishlist.", status: :see_other
  end
end
