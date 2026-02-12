import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["content", "card"]

  toggle() {
    this.contentTarget.classList.toggle("hidden")
    if (this.hasCardTarget) {
      this.cardTarget.classList.toggle("hidden")
    }
  }

  show() {
    this.contentTarget.classList.remove("hidden")
    if (this.hasCardTarget) {
      this.cardTarget.classList.add("hidden")
    }
  }

  hide() {
    this.contentTarget.classList.add("hidden")
    if (this.hasCardTarget) {
      this.cardTarget.classList.remove("hidden")
    }
  }
}
