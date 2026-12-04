class RecipesController < ApplicationController
  before_action :set_recipe, only: %i[ show edit update destroy ]

  # GET /recipes or /recipes.json
  def index
    @recipes = Current.logbook.recipes.includes(:drink, :book, featured_image_attachment: :blob).order(:title)
  end

  # GET /recipes/1 or /recipes/1.json
  def show
  end

  # GET /recipes/new, optionally starting from a drink or, for a riff, from
  # the recipe it's based on (and that recipe's drink).
  def new
    based_on = Current.logbook.recipes.find_by(id: params[:based_on_id])
    @recipe = Recipe.new(based_on: based_on, drink: Current.logbook.drinks.find_by(id: params[:drink_id]) || based_on&.drink)
    4.times { @recipe.recipe_ingredients.build }
  end

  # GET /recipes/1/edit. A recipe from before ingredient lines gets them
  # filled in from its old ingredient text, to check and save.
  def edit
    if @recipe.recipe_ingredients.none? && @recipe.ingredient_section.present?
      @recipe.build_ingredient_lines_from_section
      @converting_ingredients = true
    end
  end

  # POST /recipes or /recipes.json
  def create
    @recipe = Recipe.new(recipe_params)

    respond_to do |format|
      if @recipe.save
        format.html { redirect_to @recipe, notice: "Recipe was successfully created." }
        format.json { render :show, status: :created, location: @recipe }
      else
        @recipe.recipe_ingredients.build if @recipe.ingredient_lines.none?
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @recipe.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /recipes/1 or /recipes/1.json
  def update
    respond_to do |format|
      if @recipe.update(recipe_params)
        format.html { redirect_to @recipe, notice: "Recipe was successfully updated.", status: :see_other }
        format.json { render :show, status: :ok, location: @recipe }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @recipe.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /recipes/1 or /recipes/1.json
  def destroy
    @recipe.destroy!

    respond_to do |format|
      format.html { redirect_to recipes_path, status: :see_other, notice: "Recipe was successfully destroyed." }
      format.json { head :no_content }
    end
  end

  private
    # Use callbacks to share common setup or constraints between actions.
    def set_recipe
      @recipe = Current.logbook.recipes.includes(recipe_ingredients: :ingredient).find(params.expect(:id))
    end

    # Only allow a list of trusted parameters through. The drink, book and
    # each line's ingredient are found or created by name in the current
    # logbook, so an id can't reach another logbook's records; the original of a riff is checked by the
    # model's same-logbook validation. Demo visitors can't upload photos or publish.
    def recipe_params
      permitted = params.expect(recipe: [ :title, :drink_name, :featured_image, :ingredient_section, :instruction_section,
        :description, :source, :book_title, :page, :credit, :based_on_id, :published,
        recipe_ingredients_attributes: [ [ :id, :quantity, :unit, :ingredient_name, :note, :garnish, :_destroy ] ] ])
      permitted = permitted.except(:featured_image, :published) if demo?
      permitted[:source] = permitted[:source].presence if permitted.key?(:source)
      if permitted.key?(:drink_name)
        drink_name = permitted.delete(:drink_name)
        permitted[:drink] = (Current.logbook.drinks.find_or_initialize_by_name(drink_name) if drink_name.present?)
      end
      if permitted.key?(:book_title)
        book_title = permitted.delete(:book_title)
        permitted[:book] = (Current.logbook.books.find_or_initialize_by_title(book_title) if book_title.present?)
      end
      permitted
    end
end
