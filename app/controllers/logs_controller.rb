class LogsController < ApplicationController
  # GET /log/new, or with drink_name or place_name filled in, e.g. from the
  # wishlist. With occurred_on, for another date; the form reloads its list of
  # that night's occasions this way.
  def new
    @log = DrinkLog.new(logbook: Current.logbook, person_ids: [ Current.user.person&.id ].compact,
      drink_name: params[:drink_name], place_name: params[:place_name],
      occurred_on: params[:occurred_on].presence || DrinkLog.tonight).choose_occasion
  end

  # POST /log
  def create
    @log = DrinkLog.new(log_params.merge(logbook: Current.logbook))

    if @log.save
      tasting = @log.tasting
      redirect_to tasting.occasion, notice: "#{tasting.drink.name} logged at #{tasting.occasion.place.name}."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private
    def log_params
      permitted = params.expect(drink_log: [ :occasion_id, :place_name, :place_kind, :drink_name, :occurred_on, :other_people, :notes, :photo, person_ids: [] ])
      demo? ? permitted.except(:photo) : permitted
    end
end
