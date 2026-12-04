import { Controller } from "@hotwired/stimulus"
import * as L from "leaflet"

// Pins bars on an OpenStreetMap map: solid for bars we've been to, hollow for
// ones on the wishlist. Each pin's popup names the bar and links to it.
export default class extends Controller {
  static values = { bars: Array }

  connect() {
    // A fresh container each time, since Turbo's cached copy of the page
    // keeps the last map's markup.
    const container = document.createElement("div")
    container.className = "h-full"
    this.element.replaceChildren(container)

    this.map = L.map(container, { scrollWheelZoom: false })
    L.tileLayer("https://tile.openstreetmap.org/{z}/{x}/{y}.png", {
      maxZoom: 19,
      attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
    }).addTo(this.map)

    const pins = L.featureGroup(this.barsValue.map((bar) => this.pin(bar))).addTo(this.map)
    this.map.fitBounds(pins.getBounds(), { padding: [ 40, 40 ], maxZoom: 15 })
  }

  disconnect() {
    this.map?.remove()
  }

  pin(bar) {
    const colors = getComputedStyle(document.documentElement)
    const accent = colors.getPropertyValue("--color-accent")
    return L.circleMarker([ bar.latitude, bar.longitude ], {
      radius: 9,
      weight: 2,
      color: bar.visits > 0 ? colors.getPropertyValue("--color-cream") : accent,
      fillColor: accent,
      fillOpacity: bar.visits > 0 ? 1 : 0.15
    }).bindPopup(this.popup(bar))
  }

  // Built from text nodes, since bar names are typed in by people.
  popup(bar) {
    const popup = document.createElement("div")
    const name = popup.appendChild(document.createElement("strong"))
    name.textContent = bar.name
    const details = popup.appendChild(document.createElement("div"))
    details.textContent = bar.visits > 0 ? `${bar.visits} ${bar.visits == 1 ? "visit" : "visits"}` : "On the wishlist"
    const link = popup.appendChild(document.createElement("a"))
    link.href = bar.url
    link.textContent = "Open"
    return popup
  }
}
