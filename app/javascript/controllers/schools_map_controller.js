import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["mapContainer"]
  
  connect() {
    this.map = null
    this.markers = []
    this.initialized = false
    this.hasInitializedBounds = false
    this.legendVisible = true
    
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
        this.map = L.map(this.mapContainerTarget, {
          zoomControl: false
        }).setView([52.52, 13.405], 11)

      // Define base layers
      const baseLayers = {
        "OpenStreetMap": L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
          attribution: '© <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors'
        }),
        "CartoDB Light": L.tileLayer('https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png', {
          attribution: '© <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> contributors © <a href="https://carto.com/attributions">CARTO</a>'
        })
      }

      // Define overlay layers for public transport
      const overlays = {
        "S-Bahn & U-Bahn": L.tileLayer('https://tiles.openrailwaymap.org/standard/{z}/{x}/{y}.png', {
          attribution: '© <a href="https://www.openrailwaymap.org/">OpenRailwayMap</a> contributors',
          maxZoom: 18
        })
      }

      // Add default base layer
      baseLayers["OpenStreetMap"].addTo(this.map)

      // Add layer control with custom styling
      const layerControl = L.control.layers(baseLayers, overlays, {
        position: 'topright',
        collapsed: false
      }).addTo(this.map)
      
      // Add custom headline to layer control
      const layerControlElement = document.querySelector('.leaflet-control-layers')
      if (layerControlElement) {
        const headline = document.createElement('div')
        headline.className = 'layer-control-headline'
        // Get the headline text from the data attribute set in the view
        headline.textContent = this.element.dataset.mapStyleHeadline || 'Map style'
        layerControlElement.insertBefore(headline, layerControlElement.firstChild)
      }
    
      this.initialized = true
      
      // Add legend
      this.addLegend()
      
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
      const markerIcon = this.createMarkerIcon(school)
      const marker = L.marker([school.latitude, school.longitude], {
        icon: markerIcon
      })
        .addTo(this.map)
        .bindPopup(this.createPopupContent(school))
      
      this.markers.push(marker)
    })

    // Only fit bounds on initial load, not when filtering
    if (this.markers.length > 0 && !this.hasInitializedBounds) {
      const group = new L.featureGroup(this.markers)
      this.map.fitBounds(group.getBounds().pad(0.1))
      this.hasInitializedBounds = true
    }
  }

  clearMarkers() {
    this.markers.forEach(marker => {
      this.map.removeLayer(marker)
    })
    this.markers = []
  }

  getDemandColor(demandPercentage) {
    if (!demandPercentage) return '#6C757D' // Grey for no data
    if (demandPercentage < 90) return '#28a745' // Green
    if (demandPercentage < 110) return '#ffc107' // Yellow
    return '#dc3545' // Red
  }

  getMarkerSize(studentsCount) {
    if (!studentsCount || studentsCount === 0) return 20 // Default size for no data
    
    // Size ranges: 20px (small) to 36px (large) - more balanced spread
    // Student count ranges: 0-200 (small), 200-500 (medium), 500+ (large)
    if (studentsCount < 200) return 20
    if (studentsCount < 500) return 26
    if (studentsCount < 1000) return 32
    return 36 // Large schools with 1000+ students
  }

  createMarkerIcon(school) {
    const color = this.getDemandColor(school.demand)
    const shape = this.getMarkerShape(school.school_types)
    const size = this.getMarkerSize(school.students_count)
    
    return L.divIcon({
      className: 'custom-marker',
      html: shape.html(color, size),
      iconSize: [size, size],
      iconAnchor: shape.anchor(size)
    })
  }

  getMarkerShape(schoolTypes) {
    const type = schoolTypes?.toLowerCase() || ''
    
    if (type.includes('gymnasium')) {
      // Drop shape (teardrop)
      return {
        html: (color, size) => `<div style="
          background-color: ${color};
          width: ${size}px;
          height: ${size}px;
          border-radius: 50% 50% 50% 0;
          border: 2px solid #000;
          box-shadow: 0 2px 4px rgba(0,0,0,0.3);
          transform: rotate(-45deg);
        "></div>`,
        anchor: (size) => [size/2, size]
      }
    } else if (type.includes('gemeinschaftsschule')) {
      // Circle shape
      return {
        html: (color, size) => `<div style="
          background-color: ${color};
          width: ${size}px;
          height: ${size}px;
          border-radius: 50%;
          border: 2px solid #000;
          box-shadow: 0 2px 4px rgba(0,0,0,0.3);
        "></div>`,
        anchor: (size) => [size/2, size/2]
      }
    } else if (type.includes('integrierte sekundarschule') || type.includes('iss')) {
      // Square shape
      return {
        html: (color, size) => `<div style="
          background-color: ${color};
          width: ${size}px;
          height: ${size}px;
          border: 2px solid #000;
          box-shadow: 0 2px 4px rgba(0,0,0,0.3);
        "></div>`,
        anchor: (size) => [size/2, size/2]
      }
    } else {
      // Triangle shape for others
      return {
        html: (color, size) => `<div style="
          width: 0;
          height: 0;
          border-left: ${size/2}px solid transparent;
          border-right: ${size/2}px solid transparent;
          border-bottom: ${size}px solid ${color};
          filter: drop-shadow(0 2px 4px rgba(0,0,0,0.3));
          position: relative;
        "><div style="
          position: absolute;
          top: 2px;
          left: -${size/2 - 2}px;
          width: ${size - 4}px;
          height: ${size - 4}px;
          border: 2px solid #000;
          border-top: none;
          border-right: none;
          transform: rotate(-45deg);
        "></div></div>`,
        anchor: (size) => [size/2, size]
      }
    }
  }

  createPopupContent(school) {
    let popupHtml = `
      <div class="school-popup">
        <h6 class="mb-2">
          <a href="/schools/${school.id}" target="_blank" class="text-decoration-none">
            ${school.name}
          </a>
        </h6>
        <p class="mb-1"><strong>Schultyp:</strong> ${school.school_types || 'Nicht angegeben'}</p>
        <p class="mb-1"><strong>Bezirk:</strong> ${school.district}</p>
        <p class="mb-1"><strong>Trägerschaft:</strong> ${school.federal_text}</p>
    `
    
    if (school.demand) {
      popupHtml += `<p class="mb-1"><strong>Nachfrage:</strong> ${school.demand}%</p>`
    }
    
    if (school.students_count) {
      popupHtml += `<p class="mb-1"><strong>Schüler:</strong> ${school.students_count}</p>`
    }
    
    if (school.teachers_count) {
      popupHtml += `<p class="mb-1"><strong>Lehrer:</strong> ${school.teachers_count}</p>`
    }
    
    popupHtml += `</div>`
    return popupHtml
  }

  addLegend() {
    const legend = L.control({position: 'topleft'})
    
    legend.onAdd = function(map) {
      const div = L.DomUtil.create('div', 'map-legend')
      div.innerHTML = `
        <div class="legend-header">
          <button type="button" class="legend-toggle" data-action="click->schools-map#toggleLegend">
            <i class="fas fa-chevron-up"></i>
          </button>
          <span class="legend-title" data-action="click->schools-map#toggleLegend">Legende</span>
        </div>
        <div class="legend-content">
          <h6>Schultypen (Form)</h6>
          <div class="legend-section">
            <div class="legend-item">
              <span class="legend-shape drop"></span>
              <span>Gymnasium</span>
            </div>
            <div class="legend-item">
              <span class="legend-shape circle"></span>
              <span>Gemeinschaftsschule</span>
            </div>
            <div class="legend-item">
              <span class="legend-shape square"></span>
              <span>ISS</span>
            </div>
            <div class="legend-item">
              <span class="legend-shape triangle"></span>
              <span>Andere</span>
            </div>
          </div>
          
              <h6 class="mt-3">Nachfrage (Farbe)</h6>
              <div class="legend-section">
                <div class="legend-item">
                  <span class="legend-color" style="background-color: #28a745;"></span>
                  <span>&lt; 90%</span>
                </div>
                <div class="legend-item">
                  <span class="legend-color" style="background-color: #ffc107;"></span>
                  <span>90-110%</span>
                </div>
                <div class="legend-item">
                  <span class="legend-color" style="background-color: #dc3545;"></span>
                  <span>&gt; 110%</span>
                </div>
                <div class="legend-item">
                  <span class="legend-color" style="background-color: #6C757D;"></span>
                  <span>Keine Daten</span>
                </div>
              </div>
              
              <h6 class="mt-3">Schulgröße (Größe)</h6>
              <div class="legend-section">
                <div class="legend-item">
                  <span class="legend-size" style="width: 20px; height: 20px; background-color: #ddd; border: 1px solid #000; display: inline-block; border-radius: 50%;"></span>
                  <span>&lt; 200 Schüler</span>
                </div>
                <div class="legend-item">
                  <span class="legend-size" style="width: 26px; height: 26px; background-color: #ddd; border: 1px solid #000; display: inline-block; border-radius: 50%;"></span>
                  <span>200-500 Schüler</span>
                </div>
                <div class="legend-item">
                  <span class="legend-size" style="width: 32px; height: 32px; background-color: #ddd; border: 1px solid #000; display: inline-block; border-radius: 50%;"></span>
                  <span>500-1000 Schüler</span>
                </div>
                <div class="legend-item">
                  <span class="legend-size" style="width: 36px; height: 36px; background-color: #ddd; border: 1px solid #000; display: inline-block; border-radius: 50%;"></span>
                  <span>&gt; 1000 Schüler</span>
                </div>
              </div>
          
        </div>
      `
      
      return div
    }
    
    legend.addTo(this.map)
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

  // Legend toggle functionality
  toggleLegend() {
    this.legendVisible = !this.legendVisible
    const legendContent = document.querySelector('.legend-content')
    const toggleButton = document.querySelector('.legend-toggle i')
    
    if (legendContent) {
      legendContent.style.display = this.legendVisible ? 'block' : 'none'
    }
    
    if (toggleButton) {
      toggleButton.className = this.legendVisible ? 'fas fa-chevron-up' : 'fas fa-chevron-down'
    }
  }
}
