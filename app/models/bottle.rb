# A bottle in the home bar, like "Appleton Estate 12" of aged Jamaican rum.
# Finished bottles are kept, so we can see what we've gone through.
class Bottle < ApplicationRecord
  belongs_to :ingredient
  has_one :logbook, through: :ingredient

  delegate :logbook_id, to: :ingredient, allow_nil: true

  normalizes :name, with: ->(name) { name.squish.presence }

  validates :finished_on, comparison: { less_than_or_equal_to: -> { Date.current }, message: "can't be in the future" }, allow_nil: true

  scope :open, -> { where(finished_on: nil) }
  scope :finished, -> { where.not(finished_on: nil) }

  # The form picks the ingredient by name; BottlesController finds or creates it.
  def ingredient_name
    ingredient&.name
  end

  # Only used for a new ingredient; see BottlesController.
  def ingredient_kind
    ingredient&.kind
  end

  # A bottle without a brand, like a jar of orgeat, goes by its ingredient.
  def display_name
    name || ingredient_name
  end

  def finished?
    finished_on.present?
  end
end
