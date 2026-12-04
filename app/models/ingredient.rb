# Something a recipe calls for, like "Aged Jamaican rum" or "Orgeat". Bottles
# in the home bar belong to one, so any bottle of the kind counts.
class Ingredient < ApplicationRecord
  belongs_to :logbook
  has_many :bottles, dependent: :restrict_with_error

  # Groups the home bar page; syrups will get freshness dates.
  enum :kind, { spirit: "spirit", liqueur: "liqueur", syrup: "syrup", juice: "juice", bitters: "bitters", other: "other" }, validate: true

  normalizes :name, with: ->(name) { name.squish }

  validates :name, presence: true, uniqueness: { scope: :logbook_id, case_sensitive: false }

  # Finds an ingredient by name, ignoring case and extra spaces, or builds a new one.
  # Call it on a logbook's ingredients: logbook.ingredients.find_or_initialize_by_name("orgeat").
  def self.find_or_initialize_by_name(name)
    name = normalize_value_for(:name, name)
    where("lower(name) = ?", name.downcase).first || new(name: name)
  end
end
