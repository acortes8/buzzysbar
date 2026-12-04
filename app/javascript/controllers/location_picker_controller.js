import { Controller } from "@hotwired/stimulus"
import * as L from "leaflet"

// Picks a bar's location on a map: click to drop a pin, drag it to adjust.
// The pin fills in the hidden latitude and longitude fields. Homes don't
// keep a location, so choosing "home" hides the map and clears the pin.
export default class extends Controller {
  static targets = [ "kind", "section", "map", "latitude", "longitude" ]
  static values = { center: Array, zoom: Number }

  connect() {
    const container = document.createElement("div")
    container.className = "h-72 rounded-xl"
    this.mapTarget.replaceChildren(container)

    this.map = L.map(container)
    L.tileLayer("https://tile.openstreetmap.org/{z}/{x}/{y}.png", {
      maxZoom: 19,
      attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
    }).addTo(this.map)

    const location = this.location
    this.map.setView(location || this.centerValue, location ? 15 : this.zoomValue)
    if (location) this.place(location)
    this.map.on("click", (event) => this.place(event.latlng))
    this.toggle()
  }

  disconnect() {
    this.map?.remove()
    this.marker = null
  }

  toggle() {
    const home = this.kindTarget.value == "home"
    this.sectionTarget.hidden = home
    if (home) {
      this.clear()
    } else {
      this.map.invalidateSize()
    }
  }

  clear() {
    this.marker?.remove()
    this.marker = null
    this.latitudeTarget.value = ""
    this.longitudeTarget.value = ""
  }

  place(latlng) {
    if (this.marker) {
      this.marker.setLatLng(latlng)
    } else {
      const icon = L.divIcon({ className: "rounded-full border-2 border-cream bg-accent", iconSize: [ 20, 20 ] })
      this.marker = L.marker(latlng, { icon, draggable: true, keyboard: false }).addTo(this.map)
      this.marker.on("dragend", () => this.store(this.marker.getLatLng()))
    }
    this.store(latlng)
  }

  store({ lat, lng }) {
    this.latitudeTarget.value = lat.toFixed(6)
    this.longitudeTarget.value = L.latLng(lat, lng).wrap().lng.toFixed(6)
  }

  get location() {
    const latitude = parseFloat(this.latitudeTarget.value)
    const longitude = parseFloat(this.longitudeTarget.value)
    return isNaN(latitude) || isNaN(longitude) ? null : [ latitude, longitude ]
  }
}
