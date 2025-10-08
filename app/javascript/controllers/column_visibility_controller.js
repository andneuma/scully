import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["checkbox"]

  connect() {
    this.setupEventListeners()
    this.initializeColumnStates()
  }

  setupEventListeners() {
    this.checkboxTargets.forEach(checkbox => {
      checkbox.addEventListener('change', (event) => {
        this.toggleColumn(event.target.dataset.column, event.target.checked)
      })
    })
  }

  initializeColumnStates() {
    this.checkboxTargets.forEach(checkbox => {
      const column = checkbox.dataset.column
      const isChecked = checkbox.checked
      this.toggleColumn(column, isChecked)
    })
  }

  toggleColumn(columnName, isVisible) {
    // Toggle header column
    const headerColumn = document.querySelector(`th.column-${columnName}`)
    if (headerColumn) {
      if (isVisible) {
        headerColumn.classList.remove('d-none')
      } else {
        headerColumn.classList.add('d-none')
      }
    }

    // Toggle all body columns for this column
    const bodyColumns = document.querySelectorAll(`td.column-${columnName}`)
    bodyColumns.forEach(column => {
      if (isVisible) {
        column.classList.remove('d-none')
      } else {
        column.classList.add('d-none')
      }
    })
  }
}
