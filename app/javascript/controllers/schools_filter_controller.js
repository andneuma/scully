import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form", "toggleButton"]
  
  connect() {
    console.log("Stimulus schools-filter controller connected")
    console.log("Controller element:", this.element)
    
    // Set up Bootstrap collapse event listeners for chevron rotation in expandable table rows
    this.setupCollapseListeners()
    
    // Initialize filter state
    this.filterVisible = true
    
    // Add direct click listeners as backup
    this.addDirectClickListeners()
  }
  
  addDirectClickListeners() {
    // Add direct click listeners to buttons
    const toggleButtons = document.querySelectorAll('[data-action*="toggleFilter"]')
    console.log("Found toggle buttons:", toggleButtons.length)
    
    toggleButtons.forEach(button => {
      button.addEventListener('click', (e) => {
        console.log("Direct click listener triggered")
        e.preventDefault()
        this.toggleFilter()
      })
    })
  }
  
  toggleFilter() {
    console.log("toggleFilter called, current state:", this.filterVisible)
    alert("Toggle filter clicked!") // Temporary debug
    this.filterVisible = !this.filterVisible
    
    const filterColumn = document.getElementById('filterColumn')
    const contentColumn = document.getElementById('contentColumn')
    const showFiltersBtn = document.getElementById('showFiltersBtn')
    
    console.log("Elements found:", { filterColumn, contentColumn, showFiltersBtn })
    
    if (this.filterVisible) {
      // Show filter sidebar
      filterColumn.classList.remove('col-lg-0')
      filterColumn.classList.add('col-lg-3')
      contentColumn.classList.remove('col-lg-12')
      contentColumn.classList.add('col-lg-9')
      
      // Show filter content
      const filterCollapse = document.getElementById('filterCollapse')
      if (filterCollapse) {
        filterCollapse.classList.add('show')
      }
      
      // Hide show filters button
      if (showFiltersBtn) {
        showFiltersBtn.classList.add('d-none')
      }
    } else {
      // Hide filter sidebar
      filterColumn.classList.remove('col-lg-3')
      filterColumn.classList.add('col-lg-0')
      contentColumn.classList.remove('col-lg-9')
      contentColumn.classList.add('col-lg-12')
      
      // Hide filter content
      const filterCollapse = document.getElementById('filterCollapse')
      if (filterCollapse) {
        filterCollapse.classList.remove('show')
      }
      
      // Show show filters button
      if (showFiltersBtn) {
        showFiltersBtn.classList.remove('d-none')
      }
    }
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
