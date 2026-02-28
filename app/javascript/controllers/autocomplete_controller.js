import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["input", "dropdown", "hiddenId"]
  static values = { url: String, delay: { type: Number, default: 300 } }

  connect() {
    this.timeout = null
  }

  search() {
    clearTimeout(this.timeout)
    const query = this.inputTarget.value.trim()

    if (query.length < 2) {
      this.hideDropdown()
      return
    }

    this.timeout = setTimeout(() => {
      this.fetchResults(query)
    }, this.delayValue)
  }

  async fetchResults(query) {
    const url = new URL(this.urlValue, window.location.origin)
    url.searchParams.set("q", query)

    try {
      const response = await fetch(url, {
        headers: { "Accept": "application/json" }
      })
      const plants = await response.json()
      this.showDropdown(plants)
    } catch (e) {
      this.hideDropdown()
    }
  }

  showDropdown(plants) {
    if (plants.length === 0) {
      this.hideDropdown()
      return
    }

    this.dropdownTarget.innerHTML = plants.map(p =>
      `<button type="button" class="autocomplete__option" data-action="click->autocomplete#select" data-id="${p.id}" data-name="${this.escapeHtml(p.name)}">${this.escapeHtml(p.name)}</button>`
    ).join("")
    this.dropdownTarget.classList.add("autocomplete__dropdown--open")
  }

  hideDropdown() {
    this.dropdownTarget.innerHTML = ""
    this.dropdownTarget.classList.remove("autocomplete__dropdown--open")
  }

  select(event) {
    const btn = event.currentTarget
    this.inputTarget.value = btn.dataset.name
    if (this.hasHiddenIdTarget) {
      this.hiddenIdTarget.value = btn.dataset.id
    }
    this.hideDropdown()
  }

  escapeHtml(text) {
    const div = document.createElement("div")
    div.textContent = text
    return div.innerHTML
  }

  disconnect() {
    clearTimeout(this.timeout)
  }
}
