import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["mapContainer"]
  
  connect() {
    this.map = null
    this.markers = []
    this.initialized = false
    
    // Listen for schoolsFiltered events
    this.element.addEventListener('schoolsFiltered', this.handleSchoolsFiltered.bind(this))
    
    // Listen for tab shown events
    this.element.addEventListener('shown.bs.tab', this.handleTabShown.bind(this))
  }

  disconnect() {
    // Clean up event listeners
    this.element.removeEventListener('schoolsFiltered', this.handleSchoolsFiltered.bind(this))
    this.element.removeEventListener('shown.bs.tab', this.handleTabShown.bind(this))
    
    // Clean up map if it exists
    if (this.map) {
      this.map.remove()
      this.map = null
    }
  }

  initializeMap() {
    if (this.initialized || !this.hasMapContainerTarget) {
      return
    }
    
    // Check if Leaflet is available
    if (typeof L === 'undefined') {
      console.error('Leaflet library not loaded')
      return
    }
    
    try {
      // Initialize Leaflet map
      this.map = L.map(this.mapContainerTarget).setView([52.52, 13.405], 11)

      // Add OpenStreetMap tiles
      L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        attribution: '© <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
    }).addTo(this.map)
    
      this.initialized = true
      
      // Load initial data
      this.loadInitialData()
    } catch (error) {
      console.error('Error initializing map:', error)
    }
  }

  updateMarkers(schools) {
    if (!this.map) {
      return
    }

    // Clear existing markers
    this.clearMarkers()

    // Filter schools with valid coordinates
    const schoolsWithCoords = schools.filter(school => 
      school.latitude && school.longitude && 
      !isNaN(parseFloat(school.latitude)) && 
      !isNaN(parseFloat(school.longitude))
    )

    // Add markers for each school
    schoolsWithCoords.forEach(school => {
      const marker = L.marker([school.latitude, school.longitude])
        .addTo(this.map)
        .bindPopup(this.createPopupContent(school))
      
      this.markers.push(marker)
    })

    // Fit map to show all markers if there are any
    if (this.markers.length > 0) {
      const group = new L.featureGroup(this.markers)
      this.map.fitBounds(group.getBounds().pad(0.1))
    }
  }

  clearMarkers() {
    this.markers.forEach(marker => {
      this.map.removeLayer(marker)
    })
    this.markers = []
  }

  createPopupContent(school) {
    return `
          <div class="school-popup">
        <h6 class="mb-2">${school.name}</h6>
        <p class="mb-1"><strong>Bezirk:</strong> ${school.district}</p>
        <p class="mb-1"><strong>Adresse:</strong> ${school.address}</p>
        <p class="mb-1"><strong>Trägerschaft:</strong> ${school.federal_text}</p>
        ${school.school_types ? `<p class="mb-0"><strong>Schultyp:</strong> ${school.school_types}</p>` : ''}
      </div>
    `
  }

  handleSchoolsFiltered(event) {
    const schools = event.detail.schools
    this.updateMarkers(schools)
  }

  loadInitialData() {
    // Fetch schools data directly
    fetch('/schools.json')
      .then(response => response.json())
      .then(data => {
        this.updateMarkers(data.schools)
      })
      .catch(error => {
        console.error('Error loading schools data:', error)
      })
  }

  handleTabShown(event) {
    // Check if this is the map tab being shown
    if (event.target.getAttribute('data-bs-target') === '#map-pane') {
      this.activateMap()
    }
  }

  // Method to be called when map tab is activated
  activateMap() {
    // Wait for tab transition to complete
    setTimeout(() => {
      this.initializeMap()
      
      // Trigger resize to ensure map displays correctly
      if (this.map) {
        setTimeout(() => {
          this.map.invalidateSize()
        }, 100)
      }
    }, 300)
  }
}
