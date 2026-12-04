# Numbers about a logbook for the stats page: how much we've logged, which
# drinks we have most and like best, where we go, and how each person rates.
# Averages work like the rankings: a drink's score is the mean of its
# tastings' averages.
class LogbookStats
  DrinkStat = Data.define(:drink, :tastings_count, :ratings_count, :average_score)
  BarStat = Data.define(:place, :visits, :last_visit)
  PersonStat = Data.define(:person, :ratings_count, :average_score, :favorite_drink)
  MonthCount = Data.define(:month, :tastings_count)

  # A drink needs this many ratings to be among the best rated, so a single
  # 5 doesn't top the list.
  MIN_RATINGS = 2

  attr_reader :logbook

  def initialize(logbook)
    @logbook = logbook
  end

  def occasions_count
    occasions.size
  end

  def tastings_count
    tastings.size
  end

  def drinks_tried_count
    tastings.map(&:drink).uniq.size
  end

  def bars_visited_count
    occasions.map(&:place).select(&:bar?).uniq.size
  end

  def most_logged_drinks(limit: 5)
    drink_stats.sort_by { |stat| [ -stat.tastings_count, stat.drink.name ] }.first(limit)
  end

  def best_rated_drinks(limit: 5)
    drink_stats.select { |stat| stat.ratings_count >= MIN_RATINGS }
      .sort_by { |stat| [ -stat.average_score, stat.drink.name ] }.first(limit)
  end

  def most_visited_bars(limit: 5)
    occasions.select { |occasion| occasion.place.bar? }.group_by(&:place)
      .map { |place, visits| BarStat.new(place:, visits: visits.size, last_visit: visits.map(&:occurred_on).max) }
      .sort_by { |stat| [ -stat.visits, stat.place.name ] }.first(limit)
  end

  # Drinks logged in each of the last few months, oldest first, including
  # months with none. Each month is its first day.
  def tastings_by_month(months: 12)
    counts = tastings.group_by { |tasting| tasting.occasion.occurred_on.beginning_of_month }.transform_values(&:size)
    (months - 1).downto(0).map do |ago|
      month = Date.current.beginning_of_month << ago
      MonthCount.new(month:, tastings_count: counts.fetch(month, 0))
    end
  end

  # Everyone who has rated something, most ratings first. A person's favorite
  # drink is the one they've rated highest on average.
  def people
    tastings.flat_map(&:ratings).group_by(&:person).map do |person, ratings|
      by_drink = ratings.group_by { |rating| rating.tasting.drink }.transform_values { |ratings| mean(ratings.map(&:score)) }
      favorite_drink = by_drink.min_by { |drink, score| [ -score, drink.name ] }.first
      PersonStat.new(person:, ratings_count: ratings.size, average_score: mean(ratings.map(&:score)), favorite_drink:)
    end.sort_by { |stat| [ -stat.ratings_count, stat.person.name ] }
  end

  private
    def occasions
      @occasions ||= logbook.occasions.includes(:place).to_a
    end

    def tastings
      @tastings ||= Tasting.joins(:occasion).where(occasions: { logbook_id: logbook.id })
        .includes(:drink, occasion: :place, ratings: :person).to_a
    end

    def drink_stats
      @drink_stats ||= tastings.group_by(&:drink).map do |drink, tastings|
        DrinkStat.new(drink:, tastings_count: tastings.size, ratings_count: tastings.sum { |tasting| tasting.ratings.size },
          average_score: mean(tastings.filter_map(&:average_score)))
      end
    end

    def mean(scores)
      scores.sum / scores.size if scores.any?
    end
end
