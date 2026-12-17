# Logs a drink in one step, for use at the table. Adds the tasting to the
# chosen occasion (one already logged that night), or else finds or creates
# the place and the occasion there on that date; also the drink and any new
# people, all within the given logbook. This is the only way an occasion
# starts. Only the drink and an occasion or place name are required; a new
# place is a bar unless place_kind says it's a home.
class DrinkLog
  include ActiveModel::Model
  include ActiveModel::Attributes

  # The occasion_id for "somewhere else": a place by name instead.
  NEW_PLACE = "new"
  # A drink logged before 5 AM belongs to the night before.
  NIGHT_ENDS_AT = 5.hours

  attribute :occasion_id, :string
  attribute :place_name, :string
  attribute :place_kind, :string
  attribute :drink_name, :string
  attribute :occurred_on, :date, default: -> { tonight }
  attribute :person_ids, default: -> { [] }
  attribute :other_people, :string
  attribute :notes, :string
  attribute :photo

  attr_accessor :logbook

  validates :drink_name, :occurred_on, presence: true
  validates :place_name, presence: true, unless: :occasion
  validate :occasion_in_logbook

  attr_reader :tasting

  def self.tonight
    (Time.current - NIGHT_ENDS_AT).to_date
  end

  # Starts a log for another drink at an existing occasion.
  def self.for_occasion(occasion)
    new(logbook: occasion.logbook, occasion_id: occasion.id.to_s, occurred_on: occasion.occurred_on, person_ids: occasion.person_ids)
  end

  # The occasions already logged on this log's date, most recently logged to
  # first.
  def occasions_that_night
    @occasions_that_night ||= logbook.occasions.where(occurred_on: occurred_on).includes(:place, :people, :tastings)
      .sort_by { |occasion| occasion.tastings.map(&:created_at).max || occasion.created_at }.reverse
  end

  # Picks an occasion when none was chosen: the one at the place named, if
  # any, or else the latest that night, so the next drink of the night is one
  # tap; with none, a new place. Checks who came to the occasion picked.
  def choose_occasion
    return self if occasion_id.present?

    chosen = if place_name.present?
      occasions_that_night.find { |occasion| occasion.place.name.casecmp?(place_name.squish) }
    else
      occasions_that_night.first
    end
    self.occasion_id = chosen&.id&.to_s || NEW_PLACE
    self.person_ids = (person_ids + chosen.person_ids).uniq if chosen
    self
  end

  def occasion
    return if occasion_id.blank? || occasion_id == NEW_PLACE
    @occasion ||= logbook.occasions.find_by(id: occasion_id)
  end

  def save
    return false if invalid?

    ActiveRecord::Base.transaction do
      occasion = self.occasion || logbook.occasions.find_or_create_by!(place: place, occurred_on: occurred_on)
      (people - occasion.people).each { |person| occasion.people << person }
      @tasting = occasion.tastings.create!(drink: drink, notes: notes, photo: photo.presence)
    end
    true
  rescue ActiveRecord::RecordInvalid => invalid
    invalid.record.errors.each { |error| errors.add(:base, error.full_message) }
    false
  end

  private
    def occasion_in_logbook
      errors.add(:occasion_id, "isn't in this logbook") if occasion_id.present? && occasion_id != NEW_PLACE && occasion.nil?
    end

    def place
      logbook.places.find_or_initialize_by_name(place_name).tap do |place|
        place.kind = place_kind if place.new_record? && Place.kinds.key?(place_kind)
        place.save!
      end
    end

    def drink
      logbook.drinks.find_or_initialize_by_name(drink_name).tap(&:save!)
    end

    def people
      @people ||= (logbook.people.where(id: person_ids.compact_blank).to_a + other_people_names.map do |name|
        logbook.people.where("lower(name) = ?", name.downcase).first || logbook.people.create!(name: name)
      end).uniq
    end

    def other_people_names
      other_people.to_s.split(",").map(&:squish).compact_blank.uniq(&:downcase)
    end
end
