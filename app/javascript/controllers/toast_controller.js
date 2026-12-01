import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { delay: Number }

  connect() {
    this.start()
  }

  disconnect() {
    clearTimeout(this.timeout)
  }

  start() {
    this.timeout = setTimeout(() => this.dismiss(), this.delayValue)
  }

  pause() {
    clearTimeout(this.timeout)
  }

  dismiss() {
    this.element.classList.add("opacity-0")
    setTimeout(() => this.element.remove(), 200)
  }
}
