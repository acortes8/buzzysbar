module PlacesHelper
  # "Bar" or "Home" as an outlined pill, each in its own color.
  def place_kind_tag(place, classes = nil)
    tag.span(place.kind.humanize, class: [ "tag tag-place", ("tag-home" if place.home?), classes ])
  end

  # Where the location picker starts when a bar has no pin yet: the middle of
  # our other pinned bars, or the whole US if there aren't any.
  def location_picker_start(logbook)
    bars = logbook.places.located.pluck(:latitude, :longitude)
    if bars.any?
      { center: [ bars.sum(&:first) / bars.size, bars.sum(&:last) / bars.size ].map(&:to_f), zoom: 11 }
    else
      { center: [ 39.8, -98.6 ], zoom: 4 }
    end
  end

  # What the bar map's pins need, as plain data for its Stimulus controller.
  def bar_map_pins(bars)
    bars.map do |bar|
      { name: bar.name, url: place_path(bar), latitude: bar.latitude.to_f, longitude: bar.longitude.to_f, visits: bar.occasions.size }
    end
  end
end
