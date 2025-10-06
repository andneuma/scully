import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["map"]
  
  connect() {
    console.log("Stimulus schools-map controller connected")
    this.initializeMap()
  }
  
  initializeMap() {
    // Wait for Leaflet to be available
    if (typeof L === 'undefined') {
      console.error('Leaflet is not loaded')
      return
    }
    
    // Initialize map centered on Berlin
    this.map = L.map('schools-map').setView([52.5200, 13.4050], 11)
    
    // Add OpenStreetMap tiles
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      attribution: '© OpenStreetMap contributors'
    }).addTo(this.map)
    
    // Load schools data
    this.loadSchoolsData()
  }
  
  async loadSchoolsData() {
    try {
      // Get current filter parameters from the form
      const form = document.querySelector('[data-target="schools-filter.form"]')
      const formData = new FormData(form)
      const params = new URLSearchParams(formData)
      
      // Fetch schools data with current filters
      const response = await fetch(`/schools.json?${params.toString()}`)
      const schools = await response.json()
      
      this.addSchoolMarkers(schools)
    } catch (error) {
      console.error('Error loading schools data:', error)
    }
  }
  
  addSchoolMarkers(schools) {
    // Clear existing markers
    if (this.markers) {
      this.markers.forEach(marker => this.map.removeLayer(marker))
    }
    
    this.markers = []
    
    // School type colors (matching the existing color scheme)
    const schoolTypeColors = {
      'Grundschule': '#FF6B6B',
      'Gymnasium': '#4ECDC4',
      'Integrierte Sekundarschule (ISS)': '#45B7D1',
      'Gemeinschaftsschule': '#96CEB4',
      'Förderschule': '#FFEAA7',
      'Freie Waldorfschule': '#DDA0DD',
      'Berufliches Gymnasium': '#98D8C8',
      'Berufsoberschule': '#F7DC6F',
      'Fachoberschule': '#BB8FCE',
      'Berufsschule': '#85C1E9',
      'Berufsfachschule': '#F8C471',
      'Fachschule': '#82E0AA'
    }
    
    schools.forEach(school => {
      if (school.latitude && school.longitude) {
        const color = schoolTypeColors[school.school_type] || '#6C757D'
        
        // Create custom marker icon
        const markerIcon = L.divIcon({
          className: 'custom-marker',
          html: `<div style="
            background-color: ${color};
            width: 20px;
            height: 20px;
            border-radius: 50%;
            border: 2px solid white;
            box-shadow: 0 2px 4px rgba(0,0,0,0.3);
          "></div>`,
          iconSize: [20, 20],
          iconAnchor: [10, 10]
        })
        
        // Create marker
        const marker = L.marker([school.latitude, school.longitude], {
          icon: markerIcon
        }).addTo(this.map)
        
        // Add popup
        const popupContent = `
          <div class="school-popup">
            <h6 class="mb-2">${school.name}</h6>
            <p class="mb-1"><strong>Typ:</strong> ${school.school_type || 'Nicht angegeben'}</p>
            <p class="mb-1"><strong>Bezirk:</strong> ${school.district || 'Nicht angegeben'}</p>
            <p class="mb-1"><strong>Trägerschaft:</strong> ${school.federal ? 'Staatlich' : 'Privat'}</p>
            <div class="mt-2">
              <a href="${school.url}" class="btn btn-sm btn-primary" target="_blank">
                Details anzeigen
              </a>
            </div>
          </div>
        `
        
        marker.bindPopup(popupContent)
        this.markers.push(marker)
      }
    })
    
    // Fit map to show all markers
    if (this.markers.length > 0) {
      const group = new L.featureGroup(this.markers)
      this.map.fitBounds(group.getBounds().pad(0.1))
    }
  }
  
  // Method to refresh map when filters change
  refreshMap() {
    this.loadSchoolsData()
  }
}
