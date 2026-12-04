module HomeBarsHelper
  INGREDIENT_KIND_HEADINGS = { "spirit" => "Spirits", "liqueur" => "Liqueurs", "syrup" => "Syrups",
    "juice" => "Juices", "bitters" => "Bitters", "other" => "Other" }

  # "Spirits", "Bitters", and so on, for a heading over that kind of ingredient.
  def ingredient_kind_heading(kind)
    INGREDIENT_KIND_HEADINGS.fetch(kind)
  end

  # Choices for an ingredient kind select.
  def ingredient_kind_options
    Ingredient.kinds.keys.map { |kind| [ kind.humanize, kind ] }
  end
end
