# One way of making a drink: "Hurricane" and "Smuggler's Cove Hurricane" are two
# recipes for the Hurricane. Recipes belong to a logbook through their drink.
class Recipe < ApplicationRecord
  include PhotoAttachments

  belongs_to :drink
  belongs_to :book, optional: true
  # A riff is a recipe based on another one. Deleting the original keeps its
  # riffs; they just stop pointing at it.
  belongs_to :based_on, class_name: "Recipe", optional: true, inverse_of: :riffs
  has_many :riffs, class_name: "Recipe", foreign_key: :based_on_id, inverse_of: :based_on, dependent: :nullify
  # Tastings made with this recipe. Deleting the recipe keeps the tastings.
  has_many :tastings, dependent: :nullify
  has_one :logbook, through: :drink
  has_many :recipe_ingredients, -> { order(:position) }, dependent: :destroy, inverse_of: :recipe
  accepts_nested_attributes_for :recipe_ingredients, allow_destroy: true, reject_if: :blank_ingredient_line?

  delegate :logbook_id, to: :drink, allow_nil: true

  # Where the recipe comes from; nil means it wasn't recorded. A book also has
  # a page, and a bartender or bar is named in the credit.
  enum :source, { ours: "ours", book: "book", bartender: "bartender", bar: "bar" }, prefix: true, validate: { allow_nil: true }

  # The drink is gone when a whole logbook is deleted, and so is anyone to tell.
  after_commit -> { broadcast_refresh_later_to drink.logbook, :recipes if drink }

  has_one_attached :featured_image do |attachable|
    photo_variants(attachable)
  end
  has_rich_text :ingredient_section
  has_rich_text :instruction_section
  has_rich_text :description

  normalizes :credit, with: ->(credit) { credit.squish.presence }

  before_validation :clear_unused_source_details, :find_or_build_ingredients, :number_ingredient_lines

  validates :title, presence: true, uniqueness: { scope: :drink_id }
  validates :instruction_section, presence: true
  # Recipes from before ingredient lines have rich-text ingredients instead.
  validate { errors.add(:recipe_ingredients, :blank) if ingredient_lines.none? && ingredient_section.blank? }
  validates :book, presence: true, same_logbook: true, if: :source_book?
  validates :page, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true
  validates :credit, presence: true, if: -> { source_bartender? || source_bar? }
  validates :based_on, same_logbook: true
  # Tastings using a recipe must be of the recipe's drink, so it stays put.
  validate { errors.add(:drink, "can't change once a tasting used this recipe") if drink_id_changed? && persisted? && tastings.exists? }
  validate { errors.add(:based_on, "can't be this recipe or one of its riffs") if based_on_itself? }
  # Recipes from books are someone else's work, and one with no source might
  # be from a book, so only recipes with another known source can be public.
  validates :published, absence: { message: "needs a source that isn't a book" }, unless: :publishable?
  validate { validate_photo(:featured_image, featured_image) if featured_image.attached? }

  # Published recipes for public pages. The source check repeats the
  # validation, so a recipe from a book can't slip through.
  scope :published, -> { where(published: true).where(source: %w[ ours bartender bar ]) }

  # The form picks the drink by name; RecipesController finds or creates it.
  def drink_name
    drink&.name
  end

  # Likewise for the book, by title.
  def book_title
    book&.title
  end

  # The lines that will be kept when the recipe is saved.
  def ingredient_lines
    recipe_ingredients.reject(&:marked_for_destruction?)
  end

  # Before ingredient lines, ingredients were rich text. Reads each item of
  # that text into an unsaved line, for the edit form to fill in. Goes away
  # with ingredient_section.
  def build_ingredient_lines_from_section
    ingredient_section.to_plain_text.lines.map { |line| line.sub(/\A\s*(•|\d+\.)\s*/, "").strip }.compact_blank.each do |line|
      recipe_ingredients.build(RecipeIngredient.parse(line))
    end
  end

  def publishable?
    source.present? && !source_book?
  end

  private
    # Follows the chain of originals, so a recipe can't end up based on itself,
    # directly or through its riffs.
    def based_on_itself?
      original = based_on
      while original
        return true if original == self
        original = original.based_on
      end
      false
    end

    # A new line left empty on the form is ignored.
    def blank_ingredient_line?(attributes)
      attributes["id"].blank? && attributes.values_at("quantity", "unit", "ingredient_name", "note").all?(&:blank?)
    end

    # Lines name their ingredient. Find each one in the recipe's logbook, or
    # build it there with a guessed kind, once per name.
    def find_or_build_ingredients
      return unless (logbook = drink&.logbook)

      ingredients = {}
      recipe_ingredients.select(&:ingredient_name_given?).each do |line|
        name = Ingredient.normalize_value_for(:name, line.ingredient_name.to_s)
        line.ingredient = (ingredients[name.downcase] ||= logbook.ingredients.find_or_initialize_by_name(name).tap do |ingredient|
          ingredient.kind = Ingredient.guess_kind(name) if ingredient.new_record?
        end if name.present?)
      end
    end

    def number_ingredient_lines
      ingredient_lines.each.with_index { |line, position| line.position = position }
    end

    def clear_unused_source_details
      self.book = nil unless source_book?
      self.page = nil unless source_book?
      self.credit = nil unless source_bartender? || source_bar?
    end
end
