import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

export default class extends Controller {
  static targets = ["badge"]
  static values = { url: String, interval: { type: Number, default: 30000 } }

  intervalValueChanged() {
    clearInterval(this.timer)
    this.timer = setInterval(() => this.refresh(), this.intervalValue)
  }

  disconnect() {
    clearInterval(this.timer)
  }

  async refresh() {
    const ids = [...new Set(this.badgeTargets.map((badge) => badge.dataset.ticketId))]
    if (ids.length === 0) return

    const url = new URL(this.urlValue, window.location.origin)
    url.searchParams.set("ids", ids.join(","))
    const response = await fetch(url, { headers: { Accept: "text/vnd.turbo-stream.html" } })
    if (response.ok) Turbo.renderStreamMessage(await response.text())
  }
}
