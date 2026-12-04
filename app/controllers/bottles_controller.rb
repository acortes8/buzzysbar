class BottlesController < ApplicationController
  before_action :set_bottle, only: %i[ edit update destroy ]

  # GET /bottles/new, optionally for an ingredient we already have. A new
  # bottle of a syrup is most likely a batch we just made.
  def new
    @bottle = Bottle.new(ingredient: Current.logbook.ingredients.find_by(id: params[:ingredient_id]))
    @bottle.made_on = Date.current if @bottle.ingredient&.syrup?
  end

  # GET /bottles/1/edit
  def edit
  end

  # POST /bottles
  def create
    @bottle = Bottle.new(bottle_params)

    if @bottle.save
      redirect_to home_bar_path, notice: "#{@bottle.display_name} was added."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /bottles/1, including the "Finished" button.
  def update
    if @bottle.update(bottle_params)
      redirect_to home_bar_path, notice: "#{@bottle.display_name} was updated.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /bottles/1
  def destroy
    @bottle.destroy!
    redirect_to home_bar_path, notice: "#{@bottle.display_name} was removed.", status: :see_other
  end

  private
    def set_bottle
      @bottle = Bottle.joins(:ingredient).where(ingredients: { logbook_id: Current.logbook.id }).find(params.expect(:id))
    end

    # The ingredient is found or created by name in the current logbook, so an
    # id can't reach another logbook's records. The kind only applies to a new
    # ingredient; an existing one keeps its own.
    def bottle_params
      permitted = params.expect(bottle: [ :name, :ingredient_name, :ingredient_kind, :made_on, :finished_on ])
      ingredient_kind = permitted.delete(:ingredient_kind)
      if permitted.key?(:ingredient_name)
        ingredient_name = permitted.delete(:ingredient_name)
        if ingredient_name.present?
          permitted[:ingredient] = Current.logbook.ingredients.find_or_initialize_by_name(ingredient_name)
          permitted[:ingredient].kind = ingredient_kind if permitted[:ingredient].new_record? && ingredient_kind.present?
        else
          permitted[:ingredient] = nil
        end
      end
      permitted
    end
end
