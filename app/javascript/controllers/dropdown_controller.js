import { Controller } from "@hotwired/stimulus"

// Toggles a menu panel relative to a trigger. Closes on outside click or
// Escape. Wire the trigger with `data-action="dropdown#toggle"` and place
// `click@window`/`keydown.esc@window` actions on the controller root.
export default class extends Controller {
  static targets = ["menu", "trigger"]

  toggle() {
    this.isOpen ? this.close() : this.open()
  }

  open() {
    this.menuTarget.classList.remove("hidden")
    this.triggerTarget.setAttribute("aria-expanded", "true")
  }

  close() {
    if (!this.isOpen) return
    this.menuTarget.classList.add("hidden")
    this.triggerTarget.setAttribute("aria-expanded", "false")
  }

  closeOnOutsideClick(event) {
    if (!this.element.contains(event.target)) this.close()
  }

  get isOpen() {
    return !this.menuTarget.classList.contains("hidden")
  }
}
