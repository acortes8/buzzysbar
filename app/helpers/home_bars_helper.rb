module HomeBarsHelper
  INGREDIENT_KIND_HEADINGS = { "spirit" => "Spirits", "liqueur" => "Liqueurs", "syrup" => "Syrups",
    "juice" => "Juices", "bitters" => "Bitters", "other" => "Other" }
  FRESHNESS_LABELS = { fresh: [ "Fresh", "" ], use_soon: [ "Use soon", "text-gold" ], past_it: [ "Past it", "text-danger" ] }

  # "Spirits", "Bitters", and so on, for a heading over that kind of ingredient.
  def ingredient_kind_heading(kind)
    INGREDIENT_KIND_HEADINGS.fetch(kind)
  end

  # A tag saying whether something homemade is still good, or nothing if we
  # can't tell.
  def freshness_tag(bottle)
    return unless bottle.freshness

    label, color = FRESHNESS_LABELS.fetch(bottle.freshness)
    tag.span label, class: [ "tag text-xs", color ]
  end

  # "Nov 28", for dates within about a year.
  def month_day(date)
    date.strftime("%b %-d")
  end

  # Choices for an ingredient kind select.
  def ingredient_kind_options
    Ingredient.kinds.keys.map { |kind| [ kind.humanize, kind ] }
  end
end
