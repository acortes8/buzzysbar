import { Controller } from "@hotwired/stimulus"

// Suggests names we already have as a field is typed in, in a list under the
// field that works the same on phones and desktops (a browser's own <datalist>
// popup is cramped or missing on phones). The names come from the field's
// <datalist>, which stays in the page so the field still suggests them if this
// never runs. Matches anywhere in a name, words that start with what was
// typed first; tapping one fills the field, and a new name is just typed.
export default class extends Controller {
  static targets = [ "input" ]
  static values = { limit: { type: Number, default: 50 } }

  connect() {
    this.listId = this.inputTarget.getAttribute("list") || this.inputTarget.dataset.autocompleteList
    this.names = Array.from(document.getElementById(this.listId)?.options || [], (option) => option.value)
    // Keep the id for a Turbo snapshot of the page, then turn the popup off.
    this.inputTarget.dataset.autocompleteList = this.listId
    this.inputTarget.removeAttribute("list")

    this.menu = document.createElement("ul")
    this.menu.id = `${this.inputTarget.id || this.listId}-suggestions`
    this.menu.setAttribute("role", "listbox")
    this.menu.hidden = true
    this.menu.className = "absolute inset-x-0 top-full z-30 mt-1 max-h-64 overflow-y-auto overscroll-contain rounded-xl border border-line-strong bg-lagoon-800 py-1 shadow-xl shadow-black/40"
    this.element.append(this.menu)

    this.inputTarget.setAttribute("role", "combobox")
    this.inputTarget.setAttribute("aria-autocomplete", "list")
    this.inputTarget.setAttribute("aria-controls", this.menu.id)
    this.inputTarget.setAttribute("aria-expanded", "false")
  }

  disconnect() {
    this.menu.remove()
    this.inputTarget.setAttribute("list", this.listId)
    ;[ "role", "aria-autocomplete", "aria-controls", "aria-expanded", "aria-activedescendant" ].forEach((name) => this.inputTarget.removeAttribute(name))
  }

  open() {
    const typed = this.inputTarget.value.trim()
    const matches = this.matches(typed)
    this.menu.replaceChildren(...matches.map((name, index) => this.option(name, index)))
    this.active = -1
    this.inputTarget.removeAttribute("aria-activedescendant")

    const show = matches.length > 0 && !(matches.length == 1 && matches[0] == typed)
    this.menu.hidden = !show
    this.inputTarget.setAttribute("aria-expanded", show)
    if (show) this.keepInView()
  }

  close() {
    this.menu.hidden = true
    this.inputTarget.setAttribute("aria-expanded", "false")
    this.inputTarget.removeAttribute("aria-activedescendant")
  }

  // Names containing what was typed: those with a word starting with it come
  // first, then the rest, each alphabetically (the datalist's order).
  matches(typed) {
    const query = typed.toLowerCase()
    if (!query) return this.names.slice(0, this.limitValue)

    const starts = [], contains = []
    this.names.forEach((name) => {
      const lower = name.toLowerCase()
      if (lower.split(/\s+/).some((word) => word.startsWith(query))) starts.push(name)
      else if (lower.includes(query)) contains.push(name)
    })
    return starts.concat(contains).slice(0, this.limitValue)
  }

  option(name, index) {
    const option = document.createElement("li")
    option.id = `${this.menu.id}-${index}`
    option.setAttribute("role", "option")
    option.setAttribute("aria-selected", "false")
    option.className = "flex min-h-11 cursor-pointer items-center px-4 text-cream hover:bg-lagoon-700 aria-selected:bg-lagoon-700"
    option.textContent = name
    // Picked on click, which a swipe to scroll the list never sends. Touching
    // an option mustn't move focus off the field, or the list would close first.
    option.addEventListener("pointerdown", (event) => event.preventDefault())
    option.addEventListener("click", () => {
      this.choose(name)
    })
    return option
  }

  choose(name) {
    this.inputTarget.value = name
    this.inputTarget.dispatchEvent(new Event("input", { bubbles: true }))
    this.inputTarget.dispatchEvent(new Event("change", { bubbles: true }))
    this.close()
  }

  keydown(event) {
    const options = Array.from(this.menu.children)
    if (event.key == "Escape" && !this.menu.hidden) {
      event.preventDefault()
      this.close()
    } else if (event.key == "ArrowDown" || event.key == "ArrowUp") {
      if (this.menu.hidden) this.open()
      if (!options.length) return
      event.preventDefault()
      const step = event.key == "ArrowDown" ? 1 : -1
      this.highlight((this.active + step + options.length) % options.length)
    } else if (event.key == "Enter" && !this.menu.hidden && this.active >= 0) {
      event.preventDefault()
      this.choose(options.at(this.active).textContent)
    }
  }

  highlight(index) {
    Array.from(this.menu.children).forEach((option, i) => option.setAttribute("aria-selected", i == index))
    this.active = index
    const option = this.menu.children.item(index)
    this.inputTarget.setAttribute("aria-activedescendant", option.id)
    option.scrollIntoView({ block: "nearest" })
  }

  // On a phone the keyboard covers the bottom half of the screen, so scroll
  // the page until the list sits above it.
  keepInView() {
    const viewport = window.visualViewport
    if (!viewport) return

    const hidden = this.menu.getBoundingClientRect().bottom - (viewport.offsetTop + viewport.height)
    if (hidden > 0) window.scrollBy({ top: Math.min(hidden + 8, this.inputTarget.getBoundingClientRect().top - 16) })
  }
}
