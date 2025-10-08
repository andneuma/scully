import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["header"]

  connect() {
    this.setupHeaderSorting()
    this.updateSortIcons()
  }

  setupHeaderSorting() {
    // Handle header click sorting
    this.headerTargets.forEach(header => {
      header.addEventListener('click', (event) => {
        event.preventDefault()
        const sortField = header.dataset.sort
        const currentSort = this.getCurrentSort()
        
        // Determine new sort direction
        let newSort
        if (currentSort === `${sortField}_asc`) {
          newSort = `${sortField}_desc`
        } else {
          newSort = `${sortField}_asc`
        }
        
        this.applySorting(newSort)
      })
    })
  }

  applySorting(sortValue) {
    // Update URL with new sort parameter
    const url = new URL(window.location)
    url.searchParams.set('sort', sortValue)
    
    // Navigate to new URL
    window.location.href = url.toString()
  }

  getCurrentSort() {
    const urlParams = new URLSearchParams(window.location.search)
    return urlParams.get('sort') || 'name_asc'
  }

  updateSortIcons() {
    const currentSort = this.getCurrentSort()
    const [field, direction] = currentSort.split('_')
    
    this.headerTargets.forEach(header => {
      const icon = header.querySelector('i')
      const headerField = header.dataset.sort
      
      if (headerField === field) {
        // Active sorting - show single arrow in pear color
        icon.className = direction === 'asc' ? 'fas fa-sort-up text-pear me-1' : 'fas fa-sort-down text-pear me-1'
      } else {
        // Inactive sorting - show both arrows in white
        icon.className = 'fas fa-sort text-white me-1'
      }
    })
  }
}
