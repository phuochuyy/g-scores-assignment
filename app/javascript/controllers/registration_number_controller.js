import { Controller } from "@hotwired/stimulus"

// Live validation for the 8-digit registration number search field.
export default class extends Controller {
  static targets = ["input", "error"]

  sanitize() {
    const digitsOnly = this.inputTarget.value.replace(/\D/g, "").slice(0, 8)
    if (digitsOnly !== this.inputTarget.value) this.inputTarget.value = digitsOnly
    this.validate()
  }

  submit(event) {
    if (!this.validate({ showEmpty: true })) event.preventDefault()
  }

  validate({ showEmpty = false } = {}) {
    const value = this.inputTarget.value.trim()
    const valid = /^[0-9]{8}$/.test(value)
    const showError = !valid && (value !== "" || showEmpty)

    this.inputTarget.classList.toggle("is-valid", valid)
    this.inputTarget.classList.toggle("is-invalid", showError)
    this.errorTarget.hidden = !showError
    return valid
  }
}
