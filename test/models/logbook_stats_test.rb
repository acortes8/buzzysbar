require "test_helper"

class LogbookStatsTest < ActiveSupport::TestCase
  setup do
    occasion = logbooks(:family).occasions.create!(place: places(:bar), occurred_on: "2026-10-15", people: [ people(:one), people(:guest) ])
    occasion.tastings.create!(drink: drinks(:mai_tai), ratings_attributes: [ { person: people(:one), score: 3.5 }, { person: people(:guest), score: 4 } ])
    occasion.tastings.create!(drink: drinks(:saturn), ratings_attributes: [ { person: people(:one), score: 5 } ])
    @stats = LogbookStats.new(logbooks(:family))
  end

  test "counts only this logbook's records" do
    assert_equal 2, @stats.occasions_count
    assert_equal 3, @stats.tastings_count
    assert_equal 2, @stats.drinks_tried_count
    assert_equal 1, @stats.bars_visited_count
  end

  test "most logged drinks come first" do
    assert_equal [ [ drinks(:mai_tai), 2 ], [ drinks(:saturn), 1 ] ], @stats.most_logged_drinks.map { |stat| [ stat.drink, stat.tastings_count ] }
  end

  test "best rated drinks need enough ratings, averaging each tasting's average" do
    stat = @stats.best_rated_drinks.sole
    assert_equal drinks(:mai_tai), stat.drink
    assert_equal 3, stat.ratings_count
    assert_equal (4.5 + 3.75) / 2, stat.average_score
  end

  test "bars we go to most, with the last visit" do
    stat = @stats.most_visited_bars.sole
    assert_equal places(:bar), stat.place
    assert_equal 2, stat.visits
    assert_equal Date.new(2026, 10, 15), stat.last_visit
  end

  test "each person's ratings, average and favorite drink" do
    one, guest = @stats.people
    assert_equal [ people(:one), 3, drinks(:saturn) ], [ one.person, one.ratings_count, one.favorite_drink ]
    assert_in_delta 13 / 3.0, one.average_score
    assert_equal [ people(:guest), 1, drinks(:mai_tai) ], [ guest.person, guest.ratings_count, guest.favorite_drink ]
  end

  test "drinks logged per month, oldest first, with empty months" do
    travel_to Date.new(2026, 11, 20) do
      months = LogbookStats.new(logbooks(:family)).tastings_by_month(months: 3)
      assert_equal [ Date.new(2026, 9, 1), Date.new(2026, 10, 1), Date.new(2026, 11, 1) ], months.map(&:month)
      assert_equal [ 0, 3, 0 ], months.map(&:tastings_count)
    end
  end

  test "an empty logbook has no stats" do
    stats = LogbookStats.new(Logbook.create!(name: "Empty"))
    assert_equal 0, stats.tastings_count
    assert_empty stats.most_logged_drinks
    assert_empty stats.people
  end
end
