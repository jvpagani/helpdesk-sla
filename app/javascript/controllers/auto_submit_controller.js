import { Controller } from "@hotwired/stimulus"

const TYPING = "input[type=text], input[type=search], textarea"

export default class extends Controller {
  static values = { delay: { type: Number, default: 300 } }

  submit(event) {
    if (event.target.matches(TYPING)) return
    this.element.requestSubmit()
  }

  debounce(event) {
    if (!event.target.matches(TYPING)) return
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => this.element.requestSubmit(), this.delayValue)
  }

  disconnect() {
    clearTimeout(this.timeout)
  }
}
