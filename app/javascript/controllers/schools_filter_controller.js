import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form", "results", "mobileResults", "count"]
  static values = { 
    schools: Array,
    currentUser: Object,
    baseUrl: String
  }
  
  connect() {
    alert("Stimulus connected!")
    this.initializeFilters()
    
    // Apply filters on page load if there are URL parameters
    const urlParams = new URLSearchParams(window.location.search)
    if (urlParams.toString()) {
      alert("URL has params, applying filters")
      this.applyFilters()
    }
    
    // Set up Bootstrap collapse event listeners for chevron rotation
    this.setupCollapseListeners()
  }
  
  setupCollapseListeners() {
    // Listen for all collapse show/hide events on the document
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
  
  initializeFilters() {
    // Set up initial state
    this.filters = {
      search: "",
      subscribed_only: false
    }
    
    // Bind form events
    this.bindFormEvents()
  }
  
  bindFormEvents() {
    // Auto-submit on filter changes
    this.formTarget.addEventListener("change", this.debounce(() => {
      this.applyFilters()
    }, 300))
    
    // Search input
    const searchInput = this.formTarget.querySelector('input[name="search"]')
    if (searchInput) {
      searchInput.addEventListener("input", this.debounce(() => {
        this.applyFilters()
      }, 300))
    }
    
    // Checkbox changes
    const checkboxes = this.formTarget.querySelectorAll('input[type="checkbox"]')
    checkboxes.forEach(checkbox => {
      checkbox.addEventListener("change", this.debounce(() => {
        this.applyFilters()
      }, 300))
    })
  }
  
  applyFilters() {
    const formData = new FormData(this.formTarget)
    // Get all values (checkboxes send multiple values)
    const filters = {}
    for (const [key, value] of formData.entries()) {
      filters[key] = value // Last value wins (matches Rails behavior)
    }
    console.log('FormData filters:', filters)
    
    // Update URL without page reload
    this.updateURL(filters)
    
    // Filter schools
    const filteredSchools = this.filterSchools(filters)
    
    // Update UI
    this.updateResults(filteredSchools)
    this.updateCount(filteredSchools.length)
  }
  
  filterSchools(filters) {
    console.log('=== filterSchools called ===')
    console.log('Filters:', filters)
    let schools = [...this.schoolsValue]
    console.log('Total schools:', schools.length)

    // Search filter (text input)
    if (filters.search) {
      const query = filters.search.toLowerCase()
      schools = schools.filter(school =>
        school.name.toLowerCase().includes(query)
      )
    }
    
    // School type filter (OR logic)
    const schoolTypeFilters = Object.keys(filters).filter(key => key.startsWith('school_type_') && filters[key] === '1')
    if (schoolTypeFilters.length > 0) {
      schools = schools.filter(school => {
        return schoolTypeFilters.some(filter => {
          const schoolTypeId = filter.replace('school_type_', '')
          return school.school_type_id == schoolTypeId
        })
      })
    }
    
    // District filter (OR logic)
    const districtFilters = Object.keys(filters).filter(key => key.startsWith('district_') && filters[key] === '1')
    if (districtFilters.length > 0) {
      schools = schools.filter(school => {
        return districtFilters.some(filter => {
          const districtName = filter.replace('district_', '').replace(/-/g, ' ')
          return school.district && school.district.toLowerCase() === districtName.toLowerCase()
        })
      })
    }
    
    // Federal status filter (OR logic)
    const federalFilters = Object.keys(filters).filter(key => key.startsWith('federal_') && filters[key] === '1')
    if (federalFilters.length > 0) {
      console.log('Federal filters active:', federalFilters)
      const beforeCount = schools.length
      schools = schools.filter(school => {
        return federalFilters.some(filter => {
          if (filter === 'federal_state') {
            return school.federal === true
          } else if (filter === 'federal_private') {
            return school.federal === false
          }
          return false
        })
      })
      console.log(`Filtered ${beforeCount} -> ${schools.length} schools`)
      console.log('Sample school federal values:', schools.slice(0, 3).map(s => s.federal))
    }
    
    // Favorites filter
    if (filters.subscribed_only === "1") {
      const currentUserId = this.currentUserValue?.id
      schools = schools.filter(school => 
        school.subscriptions && school.subscriptions.some(sub => sub.user_id === currentUserId)
      )
    }
    
    return schools
  }
  
  updateResults(schools) {
    // Update desktop table view
    if (schools.length === 0) {
      this.resultsTarget.innerHTML = this.renderNoResults()
    } else {
      this.resultsTarget.innerHTML = this.renderTableRows(schools)
    }
    
    // Update mobile card view
    if (this.hasMobileResultsTarget) {
      if (schools.length === 0) {
        this.mobileResultsTarget.innerHTML = this.renderNoResultsMobile()
      } else {
        this.mobileResultsTarget.innerHTML = this.renderSchools(schools)
      }
    }
  }
  
  updateCount(count) {
    if (this.hasCountTarget) {
      this.countTarget.textContent = `(${count})`
    }
  }
  
  renderNoResults() {
    return `
      <tr>
        <td class="text-center" colspan="7">
          <div class="py-4">
            <p class="text-muted mb-3">Keine Schulen gefunden</p>
            <a href="${this.baseUrlValue}" class="btn btn-outline-primary btn-sm">Filter zurücksetzen</a>
          </div>
        </td>
      </tr>
    `
  }
  
  renderNoResultsMobile() {
    return `
      <div class="col-12">
        <div class="no-results text-center py-5">
          <div class="no-results-icon mb-4">
            <i class="fas fa-search fa-4x text-muted"></i>
          </div>
          <h3 class="text-muted mb-3">Keine Schulen gefunden</h3>
          <p class="text-muted mb-4">Versuchen Sie andere Suchkriterien oder erweitern Sie Ihre Filter.</p>
          <div class="no-results-actions">
            <a href="${this.baseUrlValue}" class="btn btn-outline-primary me-2">Filter zurücksetzen</a>
            ${this.currentUserValue ? '<a href="/schools/new" class="btn bg-ultra-violet text-white">Schule hinzufügen</a>' : ''}
          </div>
        </div>
      </div>
    `
  }
  
  renderTableRows(schools) {
    return schools.map(school => {
      const degrees = school.available_degrees && school.available_degrees.length > 0
        ? school.available_degrees.sort().join(', ')
        : '<span class="text-muted">Keine</span>'
      
      const federalText = school.federal ? 'Staatlich' : 'Privat'
      
      // Build demand statistics displays (individual fields)
      let availableSpotsDisplay = '<span class="text-muted">k.A.</span>'
      let firstChoicesDisplay = '<span class="text-muted">k.A.</span>'
      let demandRatioDisplay = '<span class="text-muted">k.A.</span>'
      
      if (school.has_demand_data && school.current_demand) {
        const demand = school.current_demand
        if (demand.available_spots) {
          availableSpotsDisplay = demand.available_spots
        }
        if (demand.first_choices) {
          firstChoicesDisplay = demand.first_choices
        }
        if (demand.demand_ratio) {
          const demandClass = demand.oversubscribed ? 'text-danger' : 'text-success'
          demandRatioDisplay = `<span class="${demandClass}">${demand.demand_ratio}%</span>`
        }
      }
      
      const schoolTypeColor = school.school_type?.color || '#9eadc8'
      const schoolTypeTextColor = school.school_type?.text_color || '#ffffff'
      
      return `
        <tr class="expandable-row" aria-expanded="false">
          <td data-bs-toggle="collapse" data-bs-target="#school-details-${school.id}" style="cursor: pointer;">
            <i class="fas fa-chevron-right text-muted expand-icon"></i>
          </td>
          <td>
            <a href="/schools/${school.id}" class="text-decoration-none" target="_blank">
              ${school.name}
            </a>
          </td>
          <td>${school.display_district}</td>
          <td>
            <span class="badge" style="background-color: ${schoolTypeColor}; color: ${schoolTypeTextColor};">${school.display_school_type}</span>
          </td>
        </tr>
        <tr class="collapse" id="school-details-${school.id}">
          <td colspan="4">
            <div class="p-3 bg-light rounded">
              <div class="row">
                <div class="col-md-4">
                  <h6 class="mb-3">
                    <i class="fas fa-graduation-cap me-2"></i>
                    Weitere Informationen
                  </h6>
                  <div class="mb-2">
                    <span class="text-muted me-2">Adresse:</span>
                    <span>${(() => {
                      const parts = []
                      if (school.street) parts.push(school.street)
                      if (school.postal_code) parts.push(school.postal_code)
                      if (school.district) parts.push(school.district)
                      if (school.city) parts.push(school.city)
                      return parts.length > 0 ? parts.join(', ') : '<span class="text-muted">k.A.</span>'
                    })()}</span>
                  </div>
                  <div class="mb-2">
                    <span class="text-muted me-2">Schultyp:</span>
                    <span class="badge" style="background-color: ${schoolTypeColor}; color: ${schoolTypeTextColor};">${school.display_school_type}</span>
                  </div>
                  <div class="mb-2">
                    <span class="text-muted me-2">Abschlüsse:</span>
                    <span>${degrees}</span>
                  </div>
                  <div class="mb-2">
                    <span class="text-muted me-2">Trägerschaft:</span>
                    <span>${federalText}</span>
                  </div>
                </div>
                <div class="col-md-4">
                  <h6 class="mb-3">
                    <i class="fas fa-users me-2"></i>
                    Schulgröße
                  </h6>
                  <div class="mb-2">
                    <span class="text-muted me-2">Schüler*innen (gesamt):</span>
                    <span>${school.display_students_count}</span>
                  </div>
                  <div class="mb-2">
                    <span class="text-muted me-2">Lehrer*innen (gesamt):</span>
                    <span>${school.display_teachers_count}</span>
                  </div>
                  <div class="mb-2">
                    <span class="text-muted me-2">Verhältnis:</span>
                    <span>${school.student_teacher_ratio}</span>
                  </div>
                </div>
                <div class="col-md-4">
                  <h6 class="mb-3">
                    <i class="fas fa-chart-line me-2"></i>
                    Nachfrage
                  </h6>
                  <div class="mb-2">
                    <span class="text-muted me-2">Verfügbare Plätze:</span>
                    <span>${availableSpotsDisplay}</span>
                  </div>
                  <div class="mb-2">
                    <span class="text-muted me-2">Erstwünsche:</span>
                    <span>${firstChoicesDisplay}</span>
                  </div>
                  <div class="mb-2">
                    <span class="text-muted me-2">Nachfrage (%):</span>
                    <span>${demandRatioDisplay}</span>
                  </div>
                </div>
              </div>
            </div>
          </td>
        </tr>
      `
    }).join('')
  }
  
  renderSchools(schools) {
    const currentUserId = this.currentUserValue?.id
    
    return schools.map(school => {
      const isSubscribed = school.subscriptions && school.subscriptions.some(sub => sub.user_id === currentUserId)
      
      // Format open school date
      const openDate = school.open_school_date ? new Date(school.open_school_date).toLocaleDateString('de-DE') : 'k.A.'
      
      // Format students count - use display method or format with students_count
      const studentsCount = (school.students_count && school.students_count > 0) 
        ? `${school.students_count} Schüler*innen` 
        : school.display_students_count
      
      // Federal status badge
      const federalBadge = school.federal ? 
        '<span class="badge bg-success me-1">Staatlich</span>' : 
        '<span class="badge bg-warning me-1">Privat</span>'
      
      return `
        <div class="col-md-6 col-lg-4 mb-3">
          <div class="card school-card">
            <div class="card-header bg-ultra-violet text-white">
              <h5 class="card-title mb-0">
                <a href="/schools/${school.id}" class="text-white text-decoration-none">
                  ${school.name}
                </a>
              </h5>
            </div>
            <div class="card-body">
              <div class="mb-2">
                <span class="badge bg-powder-blue">${school.school_type?.name || 'Unknown'}</span>
                ${federalBadge}
              </div>
              <div class="mb-2">
                <small class="text-muted">
                  <i class="fas fa-users me-1"></i>${studentsCount}
                </small>
              </div>
              <div class="mb-2">
                <small class="text-muted">
                  <i class="fas fa-calendar me-1"></i>Tag der offenen Tür: ${openDate}
                </small>
              </div>
              <div class="d-flex justify-content-between align-items-center">
                <small class="text-muted">
                  <i class="fas fa-map-marker-alt me-1"></i>
                  ${school.latitude && school.longitude ? 'Geodaten verfügbar' : 'Keine Geodaten'}
                </small>
                ${isSubscribed ? '<i class="fas fa-star text-warning"></i>' : '<i class="far fa-star text-muted"></i>'}
              </div>
            </div>
          </div>
        </div>
      `
    }).join('')
  }
  
  updateURL(filters) {
    const url = new URL(window.location)
    
    // Clear existing params
    url.search = ""
    
    // Add new params
    Object.entries(filters).forEach(([key, value]) => {
      if (value && value !== "") {
        url.searchParams.set(key, value)
      }
    })
    
    // Update URL without reload
    window.history.pushState({}, "", url)
  }
  
  clearFilters() {
    // Reset form
    this.formTarget.reset()
    
    // Clear URL
    window.history.pushState({}, "", this.baseUrlValue)
    
    // Reset filters
    this.filters = {
      search: "",
      subscribed_only: false
    }
    
    // Apply reset
    this.applyFilters()
  }
  
  debounce(func, wait) {
    let timeout
    return function executedFunction(...args) {
      const later = () => {
        clearTimeout(timeout)
        func(...args)
      }
      clearTimeout(timeout)
      timeout = setTimeout(later, wait)
    }
  }
}
