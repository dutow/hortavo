import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = { url: String, frame: String, delay: { type: Number, default: 300 } }

  connect() {
    this.timeout = null
  }

  submit() {
    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => {
      const input = this.element.querySelector("input") || this.element
      const query = input.value
      const url = new URL(this.urlValue, window.location.origin)
      url.searchParams.set("q", query)

      const frame = document.getElementById(this.frameValue)
      if (frame) {
        frame.src = url.toString()
      }
    }, this.delayValue)
  }

  disconnect() {
    clearTimeout(this.timeout)
  }
}
