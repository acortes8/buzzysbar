# A bottle in the home bar, like "Appleton Estate 12" of aged Jamaican rum,
# or a homemade batch of orgeat with the date we made it. Finished bottles are
# kept, so we can see what we've gone through.
class Bottle < ApplicationRecord
  belongs_to :ingredient
  has_one :logbook, through: :ingredient

  delegate :logbook_id, to: :ingredient, allow_nil: true

  normalizes :name, with: ->(name) { name.squish.presence }

  validates :finished_on, :made_on, comparison: { less_than_or_equal_to: -> { Date.current }, message: "can't be in the future" }, allow_nil: true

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

  # The last good day of something homemade, if its ingredient says how long
  # it keeps.
  def use_by
    made_on + ingredient.keeps_for_days if made_on && ingredient.keeps_for_days
  end

  # :fresh, :use_soon in the last quarter of its life, or :past_it; nil when
  # we can't tell.
  def freshness
    return unless use_by

    days_left = (use_by - Date.current).to_i
    if days_left.negative? then :past_it
    elsif days_left <= ingredient.keeps_for_days / 4 then :use_soon
    else :fresh
    end
  end

  def past_it?
    freshness == :past_it
  end
end
