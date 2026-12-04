class IngredientsController < ApplicationController
  before_action :set_ingredient

  # GET /ingredients/1/edit
  def edit
  end

  # PATCH/PUT /ingredients/1
  def update
    if @ingredient.update(ingredient_params)
      redirect_to home_bar_path(anchor: helpers.dom_id(@ingredient)), notice: "#{@ingredient.name} was updated.", status: :see_other
    else
      render :edit, status: :unprocessable_entity
    end
  end

  # DELETE /ingredients/1
  def destroy
    if @ingredient.destroy
      redirect_to home_bar_path, notice: "#{@ingredient.name} was removed.", status: :see_other
    else
      redirect_to edit_ingredient_path(@ingredient), alert: @ingredient.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private
    def set_ingredient
      @ingredient = Current.logbook.ingredients.find(params.expect(:id))
    end

    def ingredient_params
      params.expect(ingredient: [ :name, :kind, :keeps_for_days, :on_hand ])
    end
end
