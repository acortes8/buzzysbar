# The logbook in numbers: totals, top drinks, the bars we go to most, and
# how each person rates.
class StatsController < ApplicationController
  # GET /stats
  def show
    @stats = LogbookStats.new(Current.logbook)
  end
end
