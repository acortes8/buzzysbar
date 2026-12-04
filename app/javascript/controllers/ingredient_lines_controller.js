import { Controller } from "@hotwired/stimulus"

// Adds and removes ingredient rows on the recipe form. A new row is copied
// from the template; a removed row is hidden and marked for deletion, which
// the server skips for a row it never saved.
export default class extends Controller {
  static targets = [ "list", "template" ]

  add() {
    const html = this.templateTarget.innerHTML.replace(/NEW_LINE/g, Date.now().toString())
    this.listTarget.insertAdjacentHTML("beforeend", html)
    this.listTarget.lastElementChild.querySelector("input[type=text]").focus()
  }

  remove(event) {
    const line = event.target.closest("[data-ingredient-line]")
    line.querySelector("input[name$='[_destroy]']").value = "1"
    line.hidden = true
  }
}
