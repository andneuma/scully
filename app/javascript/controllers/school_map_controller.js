import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["map"]
  static values = { 
    latitude: Number, 
    longitude: Number, 
    schoolName: String 
  }

  connect() {
    // Wait a bit to ensure Leaflet is fully loaded
    setTimeout(() => {
      this.initializeMap()
    }, 100)
  }

  initializeMap() {
    if (!this.hasLatitudeValue || !this.hasLongitudeValue) {
      console.log('No coordinates available for map')
      return
    }

    // Check if Leaflet is available
    if (typeof L === 'undefined') {
      console.error('Leaflet library not loaded')
      return
    }

    try {
      // Check if element is still in DOM
      if (!this.element || !document.contains(this.element)) {
        return
      }

      // Initialize map
      this.map = L.map(this.element, {
        zoomControl: true,
        attributionControl: false
      }).setView([this.latitudeValue, this.longitudeValue], 15)

      // Add OpenStreetMap tiles
      L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        attribution: '© OpenStreetMap contributors'
      }).addTo(this.map)

      // Add marker
      const marker = L.marker([this.latitudeValue, this.longitudeValue])
        .addTo(this.map)
        .bindPopup(this.schoolNameValue || 'School Location')

      // Fit map to marker with some padding
      this.map.fitBounds(marker.getLatLng().toBounds(200))

    } catch (error) {
      console.error('Error initializing school map:', error)
    }
  }

  disconnect() {
    if (this.map) {
      this.map.remove()
      this.map = null
    }
  }
}
