class PlacesController < ApplicationController
  before_action :set_place, only: %i[ show edit update destroy ]

  # GET /places or /places.json. Bars with a location go on the map, and the
  # passport stamps each bar we've been to, in the order we first went.
  def index
    @places = Current.logbook.places.includes(:occasions).order(:name)
    bars = @places.select(&:bar?)
    @mapped_bars = bars.select { |bar| bar.located? && (bar.occasions.any? || bar.want_to_try?) }
    @passport = bars.select { |bar| bar.occasions.any? }.sort_by { |bar| [ bar.first_visit, bar.name ] }
    @wanted_bars_count = bars.count(&:want_to_try?)
  end

  # GET /places/1 or /places/1.json
  def show
    # Opened from a visit's "View bar", so the back link returns to it.
    @from_visit = @place.occasions.find_by(id: params[:visit]) if params[:visit]
  end

  # GET /places/new
  def new
    @place = Current.logbook.places.new
  end

  # GET /places/1/edit
  def edit
  end

  # POST /places or /places.json
  def create
    @place = Current.logbook.places.new(place_params)

    respond_to do |format|
      if @place.save
        format.html { redirect_to @place, notice: "Place was successfully created." }
        format.json { render :show, status: :created, location: @place }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @place.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /places/1 or /places/1.json
  def update
    respond_to do |format|
      if @place.update(place_params)
        format.html { redirect_to @place, notice: "Place was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @place }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @place.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /places/1 or /places/1.json
  def destroy
    respond_to do |format|
      if @place.destroy
        format.html { redirect_to places_path, notice: "Place was successfully destroyed.", status: :see_other }
        format.json { head :no_content }
      else
        format.html { redirect_to @place, alert: @place.errors.full_messages.to_sentence, status: :see_other }
        format.json { render json: @place.errors, status: :unprocessable_entity }
      end
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_place
      @place = Current.logbook.places.find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through. Demo visitors are
    # anonymous, so they can't publish anything.
    def place_params
      params.expect(place: demo? ? [ :name, :kind, :review, :want_to_try, :wishlist_note, :latitude, :longitude ] : [ :name, :kind, :review, :want_to_try, :wishlist_note, :latitude, :longitude, :published ])
    end
end
