import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["output"]

  show({ params: { text } }) {
    this.outputTarget.textContent = text
  }
}
