import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["checkbox"]

  connect() {
    this.setupEventListeners()
    // Server-side column visibility is already set, no need for client-side restoration
  }

  setupTableObserver() {
    // Watch for changes to the table content
    const table = document.querySelector('table')
    if (table) {
      const observer = new MutationObserver((mutations) => {
        mutations.forEach((mutation) => {
          if (mutation.type === 'childList' && mutation.target.tagName === 'TBODY') {
            // Table content has changed, restore column states
            const savedStates = localStorage.getItem('schools_column_visibility')
            if (savedStates) {
              const columnStates = JSON.parse(savedStates)
              setTimeout(() => {
                this.applyColumnStates(columnStates)
              }, 10)
            }
          }
        })
      })
      
      observer.observe(table, {
        childList: true,
        subtree: true
      })
    }
  }

  applyColumnStates(columnStates) {
    this.checkboxTargets.forEach(checkbox => {
      const column = checkbox.dataset.column
      if (columnStates.hasOwnProperty(column)) {
        checkbox.checked = columnStates[column]
        this.toggleColumn(column, columnStates[column])
      }
    })
  }

  setupEventListeners() {
    this.checkboxTargets.forEach(checkbox => {
      checkbox.addEventListener('change', (event) => {
        // Prevent unchecking if it's the last checked item
        if (!event.target.checked && this.getCheckedCount() <= 1) {
          event.target.checked = true
          return
        }
        // Send change to server immediately
        this.updateServerState()
      })
    })
  }

  updateServerState() {
    // Send column visibility to server via URL parameters
    const columnStates = {}
    this.checkboxTargets.forEach(checkbox => {
      columnStates[checkbox.dataset.column] = checkbox.checked
    })
    
    // Get base URL without query parameters
    const baseUrl = window.location.origin + window.location.pathname
    
    // Build new query parameters
    const checkedColumns = Object.keys(columnStates).filter(column => columnStates[column])
    
    // Get current filter bar state from URL
    const currentUrl = new URL(window.location.href)
    const isFilterHidden = currentUrl.searchParams.get('filter_hidden') === 'true'
    
    // Create new URL
    let newUrl = baseUrl
    const params = []
    
    if (checkedColumns.length > 0) {
      checkedColumns.forEach(column => {
        params.push(`columns[]=${encodeURIComponent(column)}`)
      })
    }
    
    if (isFilterHidden) {
      params.push('filter_hidden=true')
    }
    
    if (params.length > 0) {
      newUrl += '?' + params.join('&')
    }
    
    // Force reload by replacing the current URL
    window.location.replace(newUrl)
  }

  getCheckedCount() {
    return this.checkboxTargets.filter(checkbox => checkbox.checked).length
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

  saveColumnStates() {
    const columnStates = {}
    this.checkboxTargets.forEach(checkbox => {
      columnStates[checkbox.dataset.column] = checkbox.checked
    })
    localStorage.setItem('schools_column_visibility', JSON.stringify(columnStates))
  }

  restoreColumnStates() {
    const savedStates = localStorage.getItem('schools_column_visibility')
    if (savedStates) {
      const columnStates = JSON.parse(savedStates)
      this.restoreWithRetry(columnStates, 0)
    }
  }

  restoreWithRetry(columnStates, attempt) {
    // Check if table is ready by looking for table elements
    const tableExists = document.querySelector('table') !== null
    const hasBodyRows = document.querySelectorAll('tbody tr').length > 0
    
    if (tableExists && hasBodyRows) {
      // Table is ready, restore states
      this.checkboxTargets.forEach(checkbox => {
        const column = checkbox.dataset.column
        if (columnStates.hasOwnProperty(column)) {
          checkbox.checked = columnStates[column]
          this.toggleColumn(column, columnStates[column])
        }
      })
    } else if (attempt < 20) {
      // Table not ready yet, retry after 100ms
      setTimeout(() => {
        this.restoreWithRetry(columnStates, attempt + 1)
      }, 100)
    }
  }
}
