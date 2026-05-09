import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form", "input"]

  connect() {
    this.timer = null
  }

  scheduleSave() {
    clearTimeout(this.timer)
    this.timer = setTimeout(() => this.save(), 350)
  }

  async save() {
    const form = this.formTarget
    const fd = new FormData(form)
    const res = await fetch(form.action, {
      method: "POST",
      headers: { "Accept": "text/vnd.turbo-stream.html" },
      body: fd
    })
    if (res.ok) {
      const html = await res.text()
      window.Turbo?.renderStreamMessage(html)
      const stamp = document.getElementById("autosave-stamp")
      if (stamp) stamp.textContent = "just now"
    }
  }
}
