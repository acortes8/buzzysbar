# Something a recipe calls for, like "Aged Jamaican rum" or "Orgeat". Bottles
# in the home bar belong to one, so any bottle of the kind counts.
class Ingredient < ApplicationRecord
  belongs_to :logbook
  has_many :bottles, dependent: :restrict_with_error
  has_many :recipe_ingredients, dependent: :restrict_with_error

  # Groups the home bar page; syrups will get freshness dates.
  enum :kind, { spirit: "spirit", liqueur: "liqueur", syrup: "syrup", juice: "juice", bitters: "bitters", other: "other" }, validate: true

  normalizes :name, with: ->(name) { name.squish }

  validates :name, presence: true, uniqueness: { scope: :logbook_id, case_sensitive: false }
  # How long something homemade, like orgeat, stays good after it's made.
  validates :keeps_for_days, numericality: { only_integer: true, greater_than: 0 }, allow_nil: true

  # Finds an ingredient by name, ignoring case and extra spaces, or builds a new one.
  # Call it on a logbook's ingredients: logbook.ingredients.find_or_initialize_by_name("orgeat").
  def self.find_or_initialize_by_name(name)
    name = normalize_value_for(:name, name)
    where("lower(name) = ?", name.downcase).first || new(name: name)
  end

  # A first guess at a new ingredient's kind from its name, so recipes can add
  # ingredients without asking: "aged rum" is a spirit, "lime juice" a juice.
  def self.guess_kind(name)
    case name.to_s.downcase
    when /\b(rum|gin|whiske?y|bourbon|rye|scotch|vodka|tequila|mezcal|brandy|cognac|pisco|cacha[cç]a|absinthe)\z/ then "spirit"
    when /\b(liqueur|cura[cç]ao|triple sec|campari|aperol|amaro|falernum|maraschino|chartreuse|dram)\z/ then "liqueur"
    when /\b(syrup|orgeat|grenadine|cordial)\z/ then "syrup"
    when /\b(juice|puree|purée)\z/ then "juice"
    when /\bbitters\z/ then "bitters"
    else "other"
    end
  end
end
