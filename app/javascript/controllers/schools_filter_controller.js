import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["form", "results", "count"]
  static values = { 
    schools: Array,
    currentUser: Object,
    baseUrl: String
  }
  
  connect() {
    console.log("Schools filter controller connected!")
    this.initializeFilters()
  }
  
  initializeFilters() {
    // Set up initial state
    this.filters = {
      search: "",
      school_type: "",
      subscribed_only: false,
      federal: "",
      students_count: "",
      open_school_date: ""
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
  }
  
  applyFilters() {
    const formData = new FormData(this.formTarget)
    const filters = Object.fromEntries(formData.entries())
    
    // Update URL without page reload
    this.updateURL(filters)
    
    // Filter schools
    const filteredSchools = this.filterSchools(filters)
    
    // Update UI
    this.updateResults(filteredSchools)
    this.updateCount(filteredSchools.length)
  }
  
  filterSchools(filters) {
    let schools = [...this.schoolsValue]
    
    // Search filter
    if (filters.search) {
      const query = filters.search.toLowerCase()
      schools = schools.filter(school => 
        school.name.toLowerCase().includes(query)
      )
    }
    
    // School type filter
    if (filters.school_type) {
      schools = schools.filter(school => 
        school.school_type_id == filters.school_type
      )
    }
    
    // Federal status filter
    if (filters.federal) {
      schools = schools.filter(school => 
        school.federal === (filters.federal === "true")
      )
    }
    
    // Students count filter
    if (filters.students_count) {
      const count = parseInt(filters.students_count)
      schools = schools.filter(school => 
        school.students_count && school.students_count >= count
      )
    }
    
    // Open school date filter
    if (filters.open_school_date) {
      const filterDate = new Date(filters.open_school_date)
      schools = schools.filter(school => 
        school.open_school_date && new Date(school.open_school_date) >= filterDate
      )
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
    // Update the schools list
    if (schools.length === 0) {
      this.resultsTarget.innerHTML = this.renderNoResults()
    } else {
      this.resultsTarget.innerHTML = this.renderSchools(schools)
    }
  }
  
  updateCount(count) {
    if (this.hasCountTarget) {
      this.countTarget.textContent = `${count} Schulen gefunden`
    }
  }
  
  renderNoResults() {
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
  
  renderSchools(schools) {
    const currentUserId = this.currentUserValue?.id
    
    return schools.map(school => {
      const isSubscribed = school.subscriptions && school.subscriptions.some(sub => sub.user_id === currentUserId)
      
      // Format open school date
      const openDate = school.open_school_date ? new Date(school.open_school_date).toLocaleDateString('de-DE') : 'Nicht angegeben'
      
      // Format students count
      const studentsCount = school.students_count ? `${school.students_count} Schüler*innen` : 'Nicht angegeben'
      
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
      school_type: "",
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
