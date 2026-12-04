# One line of a recipe, like "1 1/4 oz gin" or an orange twist to garnish. The
# ingredient is the same one bottles belong to, so the home bar can tell which
# recipes we can make.
class RecipeIngredient < ApplicationRecord
  # Each unit as stored, spelled for one and for more than one.
  UNITS = { "oz" => %w[ oz oz ], "ml" => %w[ ml ml ], "tsp" => %w[ tsp tsp ], "tbsp" => %w[ tbsp tbsp ],
    "barspoon" => %w[ barspoon barspoons ], "dash" => %w[ dash dashes ], "drop" => %w[ drop drops ], "cup" => %w[ cup cups ] }
  # The words the line reader understands for each unit, longest first.
  UNIT_WORDS = { "oz" => %w[ ounces ounce oz ], "ml" => %w[ ml ], "tsp" => %w[ teaspoons teaspoon tsp ],
    "tbsp" => %w[ tablespoons tablespoon tbsp ], "barspoon" => [ "bar spoons", "bar spoon", "barspoons", "barspoon" ],
    "dash" => %w[ dashes dash ], "drop" => %w[ drops drop ], "cup" => %w[ cups cup ] }
  # Amounts are shown as these fractions when they're close enough.
  FRACTIONS = { "1/8" => 1/8r, "1/4" => 1/4r, "1/3" => 1/3r, "3/8" => 3/8r, "1/2" => 1/2r,
    "5/8" => 5/8r, "2/3" => 2/3r, "3/4" => 3/4r, "7/8" => 7/8r }
  UNICODE_FRACTIONS = { "½" => "1/2", "¼" => "1/4", "¾" => "3/4", "⅓" => "1/3", "⅔" => "2/3", "⅛" => "1/8" }

  belongs_to :recipe
  belongs_to :ingredient

  delegate :logbook_id, to: :recipe, allow_nil: true

  normalizes :unit, with: ->(unit) { unit.presence }
  normalizes :note, with: ->(note) { note.squish.presence }

  validates :unit, inclusion: { in: UNITS.keys }, allow_nil: true
  validates :amount, numericality: { greater_than: 0 }, allow_nil: true
  validates :ingredient, same_logbook: true
  validate { errors.add(:quantity, "should be a number like 2, 1 1/2 or 0.75") if @unreadable_quantity }

  # Reads a line like "1 1/4 ounces gin, chilled" or "Garnish: orange twist"
  # into attributes for a new line. Whatever it can't read stays in the
  # ingredient name, to fix by hand.
  def self.parse(text)
    text = normalize_fractions(text.to_s.squish)
    garnish = text.sub!(/\Agarnish:\s*/i, "").present?
    quantity = text.slice!(%r{\A(\d+ \d+/\d+|\d+/\d+|\d*\.?\d+)(?=\s)})
    text = text.strip

    unit = nil
    if quantity
      unit, word = UNIT_WORDS.each_pair.lazy.filter_map { |unit, words| [ unit, words.find { |word| text.match?(/\A#{word}\b/i) } ] }.find(&:last)
      text = text.sub(/\A#{word}\.?\s*(of\s+)?/i, "") if word
    end

    name, note = text.split(/\s*,\s*/, 2)
    note = [ ("*" if name&.delete_suffix!("*")), note ].compact.join(" ").presence
    { quantity: quantity, unit: unit, ingredient_name: name, note: note, garnish: garnish }
  end

  # "1 1/4", "1/2" or "0.75" as a number, or nil if it isn't one.
  def self.parse_amount(text)
    case normalize_fractions(text.to_s.squish)
    when %r{\A(\d+) (\d+)/(\d+)\z} then $1.to_r + Rational($2.to_i, $3.to_i)
    when %r{\A(\d+)/(\d+)\z} then Rational($1.to_i, $2.to_i)
    when /\A\d*\.?\d+\z/ then $&.to_r
    end
  rescue ZeroDivisionError
    nil
  end

  # 1.25 as "1 1/4", and 0.333 as "1/3".
  def self.format_amount(amount)
    whole, part = amount.to_r.divmod(1)
    return whole.to_s if part.zero?

    fraction = FRACTIONS.find { |_, value| (part - value).abs < 0.01 }&.first
    if fraction
      [ (whole if whole.positive?), fraction ].compact.join(" ")
    else
      amount.to_d.round(3).to_s("F").delete_suffix(".0")
    end
  end

  def self.normalize_fractions(text)
    UNICODE_FRACTIONS.reduce(text) { |text, (char, fraction)| text.gsub(/(\d?)#{char}/) { [ $1.presence, fraction ].compact.join(" ") } }
  end

  # The amount as typed in the form, or as a fraction.
  def quantity
    @quantity || (self.class.format_amount(amount) if amount)
  end

  def quantity=(text)
    @quantity = text
    self.amount = self.class.parse_amount(text)
    @unreadable_quantity = text.present? && amount.nil?
  end

  # The form names the ingredient; Recipe finds or builds it in its logbook.
  attr_writer :ingredient_name

  def ingredient_name
    defined?(@ingredient_name) ? @ingredient_name : ingredient&.name
  end

  def ingredient_name_given?
    defined?(@ingredient_name)
  end

  # "1 1/4 oz", or "2" with no unit.
  def measure
    return unless amount

    spellings = UNITS[unit]
    [ quantity, (amount > 1 ? spellings.last : spellings.first if spellings) ].compact.join(" ")
  end

  # "lemon juice, freshly squeezed", or "passion fruit syrup*" for a footnote.
  def description
    return ingredient_name unless note

    note.start_with?("*") ? "#{ingredient_name}#{note}" : "#{ingredient_name}, #{note}"
  end

  def to_s
    [ measure, description ].compact.join(" ")
  end
end
