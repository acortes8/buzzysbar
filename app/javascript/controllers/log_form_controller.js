import { Controller } from "@hotwired/stimulus"

// On "Log a drink", lists the occasions already logged on the chosen date, so
// the next drink of the night only needs its name. Picking one hides the place
// name field and checks who came; "Somewhere else" brings the field back, for
// a second bar the same night. Changing the date reloads the list for that
// date, from the same page (a Turbo frame).
export default class extends Controller {
  static targets = [ "where", "newPlace", "date", "person" ]
  static values = { url: String, personIds: Array }

  pick() {
    const chosen = this.whereTarget.querySelector("input[type=radio]:checked")
    const occasion = chosen && chosen.value != "new"
    this.newPlaceTarget.hidden = occasion

    const ids = (occasion ? JSON.parse(chosen.dataset.personIds) : this.personIdsValue).map(String)
    this.personTargets.forEach((checkbox) => { checkbox.checked = ids.includes(checkbox.value) })
  }

  reload() {
    const url = new URL(this.urlValue, window.location.origin)
    url.searchParams.set("occurred_on", this.dateTarget.value)
    this.whereTarget.src = url.toString()
  }
}
