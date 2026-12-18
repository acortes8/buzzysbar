import { Controller } from "@hotwired/stimulus"

// On "Log a drink", lists the occasions already logged on the chosen date, so
// the next drink of the night only needs its name. Picking one checks who came
// (CSS hides the place name field meanwhile; "Somewhere else" brings it back,
// for a second bar the same night). Changing the date reloads the list for
// that date, from the same page (a Turbo frame).
export default class extends Controller {
  static targets = [ "where", "date", "person" ]
  static values = { url: String, personIds: Array }

  pick() {
    const chosen = this.whereTarget.querySelector("input[data-occasion]:checked")
    const ids = (chosen ? JSON.parse(chosen.dataset.personIds) : this.personIdsValue).map(String)
    this.personTargets.forEach((checkbox) => { checkbox.checked = ids.includes(checkbox.value) })
  }

  reload() {
    const url = new URL(this.urlValue, window.location.origin)
    url.searchParams.set("occurred_on", this.dateTarget.value)
    this.whereTarget.src = url.toString()
  }
}
