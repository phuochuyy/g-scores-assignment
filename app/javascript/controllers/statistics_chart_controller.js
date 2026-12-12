import { Controller } from "@hotwired/stimulus"
import { Chart, registerables } from "chart.js"

Chart.register(...registerables)

// Renders a doughnut chart of score levels for the selected subject.
export default class extends Controller {
  static targets = ["canvas", "button"]
  static values = {
    statistics: Object,
    subjectNames: Object,
    levelLabels: Object,
    levelColors: Object
  }

  connect() {
    const first = this.buttonTargets[0]?.dataset.subject
    if (first) this.show(first)
  }

  disconnect() {
    this.chart?.destroy()
    this.chart = null
  }

  select(event) {
    this.show(event.currentTarget.dataset.subject)
  }

  show(subject) {
    const stats = this.statisticsValue[subject]
    if (!stats) return

    this.buttonTargets.forEach((button) => {
      const active = button.dataset.subject === subject
      button.classList.toggle("active", active)
      button.setAttribute("aria-pressed", active)
    })

    const data = {
      labels: stats.map((s) => this.levelLabelsValue[s.level] ?? s.level),
      datasets: [{
        data: stats.map((s) => s.count),
        backgroundColor: stats.map((s) => this.levelColorsValue[s.level])
      }]
    }
    const title = `${this.subjectNamesValue[subject] ?? subject} score distribution`

    if (this.chart) {
      this.chart.data = data
      this.chart.options.plugins.title.text = title
      this.chart.update()
    } else {
      this.chart = new Chart(this.canvasTarget, {
        type: "doughnut",
        data,
        options: {
          responsive: true,
          maintainAspectRatio: false,
          plugins: { title: { display: true, text: title } }
        }
      })
    }
  }
}
