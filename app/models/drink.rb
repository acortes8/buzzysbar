class Drink < ApplicationRecord
  belongs_to :logbook
  has_many :tastings, dependent: :restrict_with_error
  has_many :recipes, dependent: :restrict_with_error

  normalizes :name, with: ->(name) { name.squish }
  normalizes :wishlist_note, with: ->(note) { note.squish.presence }

  validates :name, presence: true, uniqueness: { scope: :logbook_id, case_sensitive: false }

  # Drinks are private until someone publishes one; published drinks get a
  # public ranking page.
  scope :published, -> { where(published: true) }
  # On the wishlist; logging the drink takes it off (see Tasting).
  scope :wanted, -> { where(want_to_try: true) }

  # Finds a drink by name, ignoring case and extra spaces, or builds a new one.
  # Call it on a logbook's drinks: logbook.drinks.find_or_initialize_by_name("mai tai").
  def self.find_or_initialize_by_name(name)
    name = normalize_value_for(:name, name)
    where("lower(name) = ?", name.downcase).first || new(name: name)
  end

  # Best average score first; unrated tastings go last, newest first.
  def ranked_tastings
    tastings.sort_by { |tasting| [ -(tasting.average_score || 0), -tasting.occasion.occurred_on.jd ] }
  end

  # Each person's best rating of this drink (the most recent if tied), by name,
  # so the drink page can say who liked which version best.
  def favorite_ratings
    tastings.flat_map(&:ratings).group_by(&:person)
      .map { |_, ratings| ratings.max_by { |rating| [ rating.score, rating.tasting.occasion.occurred_on ] } }
      .sort_by { |rating| rating.person.name }
  end
end
