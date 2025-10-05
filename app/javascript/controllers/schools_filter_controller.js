import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form"]
  
  connect() {
    console.log("Stimulus schools-filter controller connected")
    
    // Set up Bootstrap collapse event listeners for chevron rotation in expandable table rows
    this.setupCollapseListeners()
  }
  
  setupCollapseListeners() {
    // Listen for all collapse show/hide events for expandable table rows
    document.addEventListener('shown.bs.collapse', (event) => {
      const collapseId = event.target.id
      if (collapseId && collapseId.startsWith('school-details-')) {
        const row = event.target.previousElementSibling
        if (row && row.classList.contains('expandable-row')) {
          row.setAttribute('aria-expanded', 'true')
        }
      }
    })
    
    document.addEventListener('hidden.bs.collapse', (event) => {
      const collapseId = event.target.id
      if (collapseId && collapseId.startsWith('school-details-')) {
        const row = event.target.previousElementSibling
        if (row && row.classList.contains('expandable-row')) {
          row.setAttribute('aria-expanded', 'false')
        }
      }
    })
  }
}
