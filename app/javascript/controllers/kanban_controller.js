import { Controller } from "@hotwired/stimulus"
import { Turbo } from "@hotwired/turbo-rails"

const HIGHLIGHT = ["ring-2", "ring-link", "bg-status-in-progress-bg/60"]

export default class extends Controller {
  static targets = ["column"]

  arm() {
    this.dragged = false
  }

  start(event) {
    this.dragged = true
    this.card = event.currentTarget
    this.allowed = this.card.dataset.allowed.split(" ")
    event.dataTransfer.effectAllowed = "move"
    event.dataTransfer.setData("text/plain", this.card.id)
    this.allowedColumns.forEach((column) => column.classList.add(...HIGHLIGHT))
  }

  over(event) {
    if (this.accepts(event.currentTarget)) event.preventDefault()
  }

  async drop(event) {
    const column = event.currentTarget
    if (!this.accepts(column)) return

    event.preventDefault()
    const card = this.card
    this.end()

    const response = await fetch(card.dataset.statusUrl, {
      method: "PATCH",
      headers: { Accept: "text/vnd.turbo-stream.html", "X-CSRF-Token": this.csrfToken },
      body: new URLSearchParams({ status: column.dataset.column, source: "queue" })
    })
    Turbo.renderStreamMessage(await response.text())
  }

  suppressClick(event) {
    if (this.dragged) event.preventDefault()
    this.dragged = false
  }

  end() {
    this.columnTargets.forEach((column) => column.classList.remove(...HIGHLIGHT))
    this.card = null
    this.allowed = []
  }

  accepts(column) {
    return Boolean(this.card) && this.allowed.includes(column.dataset.column)
  }

  get csrfToken() {
    return document.querySelector("meta[name=csrf-token]")?.content ?? ""
  }

  get allowedColumns() {
    return this.columnTargets.filter((column) => this.allowed.includes(column.dataset.column))
  }
}
