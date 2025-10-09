import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form"]
  
  connect() {
    // Set up Bootstrap collapse event listeners for chevron rotation in expandable table rows
    this.setupCollapseListeners()
    
    // Initialize filter state
    this.filterVisible = true
  }
  
  toggleFilterBar() {
    const filterColumn = document.getElementById('filterColumn')
    const contentColumn = document.getElementById('contentColumn')
    
    if (!filterColumn || !contentColumn) {
      return
    }
    
    // Toggle the entire filter column visibility
    if (filterColumn.style.display === 'none') {
      // Show filter
      filterColumn.style.display = 'block'
      contentColumn.classList.remove('col-lg-12')
      contentColumn.classList.add('col-lg-9')
      this.updateFilterBarState(false)
    } else {
      // Hide filter
      filterColumn.style.display = 'none'
      contentColumn.classList.remove('col-lg-9')
      contentColumn.classList.add('col-lg-12')
      this.updateFilterBarState(true)
    }
  }
  
  updateFilterBarState(isHidden) {
    // Navigate to URL with filter bar state
    const url = new URL(window.location.href)
    if (isHidden) {
      url.searchParams.set('filter_hidden', 'true')
    } else {
      url.searchParams.delete('filter_hidden')
    }
    window.location.href = url.toString()
  }
  
  toggleFilter() {
    this.filterVisible = !this.filterVisible
    
    const filterColumn = document.getElementById('filterColumn')
    const contentColumn = document.getElementById('contentColumn')
    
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
  
  handleFilterSubmit(event) {
    event.preventDefault()
    
    // Get form data
    const formData = new FormData(event.target)
    const params = new URLSearchParams()
    
    // Add all form data to params
    for (let [key, value] of formData.entries()) {
      if (value) {
        params.append(key, value)
      }
    }
    
    // Update URL without page refresh
    const newUrl = `${window.location.pathname}?${params.toString()}`
    window.history.pushState({}, '', newUrl)
    
    // Reload the page content
    this.reloadContent()
  }
  
  async reloadContent() {
    try {
      // Get current URL with parameters
      const response = await fetch(window.location.href)
      const html = await response.text()
      
      // Parse the response to extract the content we need
      const parser = new DOMParser()
      const doc = parser.parseFromString(html, 'text/html')
      
      // Update the results section
      const newResults = doc.querySelector('[data-target="schools-filter.results"]')
      const newMobileResults = doc.querySelector('[data-target="schools-filter.mobileResults"]')
      const newCount = doc.querySelector('[data-target="schools-filter.count"]')
      
      if (newResults) {
        const currentResults = document.querySelector('[data-target="schools-filter.results"]')
        if (currentResults) {
          currentResults.innerHTML = newResults.innerHTML
          
          // Reconnect Stimulus controllers to the new DOM elements
          // Use a small delay to ensure DOM is updated, then reconnect
          setTimeout(() => {
            // Find the main container and trigger a reconnection
            const mainContainer = document.querySelector('[data-controller*="schools-sorting"]')
            if (mainContainer) {
              // Dispatch a custom event to trigger reconnection
              const event = new CustomEvent('stimulus:reconnect', { bubbles: true })
              mainContainer.dispatchEvent(event)
            }
          }, 100)
        }
      }
      
      if (newMobileResults) {
        const currentMobileResults = document.querySelector('[data-target="schools-filter.mobileResults"]')
        if (currentMobileResults) {
          currentMobileResults.innerHTML = newMobileResults.innerHTML
        }
      }
      
      if (newCount) {
        const currentCount = document.querySelector('[data-target="schools-filter.count"]')
        if (currentCount) {
          currentCount.innerHTML = newCount.innerHTML
        }
      }
      
      // Refresh maps if any map tab is active
      this.refreshActiveMaps()
      
    } catch (error) {
      // Fallback to full page reload
      window.location.reload()
    }
  }
  
  refreshActiveMaps() {
    // Check if any map tab is active
    const mapTab = document.getElementById('map-tab')
    const demandMapTab = document.getElementById('demand-map-tab')
    const overlayMapTab = document.getElementById('overlay-map-tab')
    
    if ((mapTab && mapTab.classList.contains('active')) || 
        (demandMapTab && demandMapTab.classList.contains('active')) ||
        (overlayMapTab && overlayMapTab.classList.contains('active'))) {
      
      // Find the map controller and refresh it
      const mapElement = document.querySelector('[data-controller*="schools-map"]')
      if (mapElement) {
        const mapController = this.application.getControllerForElementAndIdentifier(mapElement, 'schools-map')
        if (mapController && mapController.loadSchoolsData) {
          // Clear existing markers first
          if (mapController.markerClusterGroup) {
            mapController.markerClusterGroup.clearLayers()
          }
          
          // Determine which map to refresh based on active tab
          let mapId = 'schools-map'
          if (demandMapTab && demandMapTab.classList.contains('active')) {
            mapId = 'demand-map'
          } else if (overlayMapTab && overlayMapTab.classList.contains('active')) {
            mapId = 'overlay-map'
          }
          
          // Load new data
          mapController.loadSchoolsData(mapId)
        }
      }
    }
  }
}
