import { Controller } from "@hotwired/stimulus"
import "leaflet.markercluster"

export default class extends Controller {
  static targets = ["map"]
  
  connect() {
    // Listen for Bootstrap tab shown event
    const mapTab = document.getElementById('map-tab')
    const demandMapTab = document.getElementById('demand-map-tab')
    const overlayMapTab = document.getElementById('overlay-map-tab')
    
    if (mapTab) {
      mapTab.addEventListener('shown.bs.tab', () => {
        setTimeout(() => {
          this.initializeMap('schools-map')
        }, 100) // Small delay to ensure tab is fully rendered
      })
    }
    
    if (demandMapTab) {
      demandMapTab.addEventListener('shown.bs.tab', () => {
        setTimeout(() => {
          this.initializeMap('demand-map')
        }, 100) // Small delay to ensure tab is fully rendered
      })
    }
    
    if (overlayMapTab) {
      overlayMapTab.addEventListener('shown.bs.tab', () => {
        setTimeout(() => {
          this.initializeMap('overlay-map')
        }, 100) // Small delay to ensure tab is fully rendered
      })
    }
    
    // Set up toggle event listeners for overlay map
    this.setupOverlayToggles()
  }
  
  initializeMap(mapId = 'schools-map') {
    // Wait for Leaflet to be available
    if (typeof L === 'undefined') {
      return
    }
    
    // Check if map container is already initialized by Leaflet
    const mapContainer = document.getElementById(mapId)
    if (mapContainer._leaflet_id) {
      return
    }
    
    // Check if our map instance already exists for this map
    if (this[mapId + 'Map']) {
      return
    }
    
    // Initialize map centered on Berlin
    this[mapId + 'Map'] = L.map(mapId).setView([52.5200, 13.4050], 11)
    this.map = this[mapId + 'Map'] // Set current map reference
    
    // Define base layers
    const baseLayers = {
      "OpenStreetMap": L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
        attribution: '© OpenStreetMap contributors'
      }),
      "CartoDB Light + Railways": L.layerGroup([
        L.tileLayer('https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png', {
          attribution: '© OpenStreetMap contributors © CARTO'
        }),
        L.tileLayer('https://tiles.openrailwaymap.org/standard/{z}/{x}/{y}.png', {
          attribution: '© OpenRailwayMap contributors',
          maxZoom: 18
        })
      ])
    }

    // Add default base layer (CartoDB Light + Railways)
    baseLayers["CartoDB Light + Railways"].addTo(this.map)

    // Add legend first (top right)
    this.addLegend(mapId)
    
    // Add layer control underneath legend
    L.control.layers(baseLayers, null, {
      position: 'topright',
      collapsed: false
    }).addTo(this.map)
    
    // Add fit bounds button
    this.addFitBoundsButton()
    
    // Load schools data
    this.loadSchoolsData(mapId)
  }
  
  getDemandColor(demandPercentage) {
    if (!demandPercentage) return '#6C757D' // Grey for no data
    
    if (demandPercentage < 90) return '#28a745' // Green
    if (demandPercentage < 110) return '#ffc107' // Yellow  
    return '#dc3545' // Red
  }
  
  getOverlayColor(school) {
    // Check which radio button is selected
    const selectedOverlay = document.querySelector('input[name="overlay-type"]:checked')?.value
    
    switch (selectedOverlay) {
      case 'demand':
        return school.demand_percentage ? this.getDemandColor(school.demand_percentage) : '#6C757D'
      case 'students':
        return school.available_spots ? this.getStudentCountColor(school.available_spots) : '#6C757D'
      case 'ratio':
        return (school.first_choices && school.available_spots) ? 
          this.getRatioColor(school.first_choices / school.available_spots) : '#6C757D'
      case 'school-type':
      default:
        return school.school_type_color || '#6C757D'
    }
  }
  
  getStudentCountColor(availableSpots) {
    if (!availableSpots) return '#6C757D'
    
    if (availableSpots < 50) return '#28a745' // Green - small schools
    if (availableSpots < 100) return '#ffc107' // Yellow - medium schools
    return '#dc3545' // Red - large schools
  }
  
  getRatioColor(ratio) {
    if (!ratio) return '#6C757D'
    
    if (ratio > 0.1) return '#28a745' // Green - good ratio (1:10 or better)
    if (ratio > 0.05) return '#ffc107' // Yellow - medium ratio (1:20)
    return '#dc3545' // Red - poor ratio (worse than 1:20)
  }
  
  setupOverlayToggles() {
    const toggles = ['toggle-school-type', 'toggle-demand', 'toggle-students', 'toggle-ratio']
    
    toggles.forEach(toggleId => {
      const toggle = document.getElementById(toggleId)
      if (toggle) {
        toggle.addEventListener('change', () => {
          this.refreshOverlayMap()
        })
      }
    })
  }
  
  refreshOverlayMap() {
    if (this['overlay-mapMap'] && this.schoolsData) {
      // Store current map view to preserve zoom and center with precise values
      const currentCenter = this.map.getCenter()
      const currentZoom = this.map.getZoom()
      
      console.log('Storing view - Center:', currentCenter.lat, currentCenter.lng, 'Zoom:', currentZoom)
      
      // Clear existing markers
      if (this.markerClusterGroup) {
        this.markerClusterGroup.clearLayers()
      }
      
      // Set flag to skip fitBounds
      this.preserveZoom = true
      
      // Add markers with current toggle settings
      this.addSchoolMarkers(this.schoolsData, 'overlay-map')
      
      // Restore the map view after a short delay to ensure markers are loaded
      setTimeout(() => {
        console.log('Restoring view - Center:', currentCenter.lat, currentCenter.lng, 'Zoom:', currentZoom)
        this.map.setView([currentCenter.lat, currentCenter.lng], currentZoom, { animate: false })
        this.preserveZoom = false
      }, 200) // Increased delay to ensure markers are fully loaded
    }
  }
  
  async loadSchoolsData(mapId = 'schools-map') {
    try {
      // Get current filter parameters from URL
      const urlParams = new URLSearchParams(window.location.search)
      const response = await fetch(`/schools.json?${urlParams.toString()}`)
      const schools = await response.json()
      
      // Store schools data for overlay map
      this.schoolsData = schools
      
      this.addSchoolMarkers(schools, mapId)
    } catch (error) {
      // Silently handle error
    }
  }
  
  addSchoolMarkers(schools, mapId = 'schools-map') {
    // Create marker cluster group
    this.markerClusterGroup = L.markerClusterGroup({
      chunkedLoading: true,
      maxClusterRadius: 20,
      spiderfyOnMaxZoom: true,
      showCoverageOnHover: false,
      zoomToBoundsOnClick: true,
      iconCreateFunction: function(cluster) {
        const childCount = cluster.getChildCount()
        let className = 'marker-cluster marker-cluster-'
        
        if (childCount < 10) {
          className += 'small'
        } else if (childCount < 100) {
          className += 'medium'
        } else {
          className += 'large'
        }
        
        return L.divIcon({
          html: '<div><span>' + childCount + '</span></div>',
          className: className,
          iconSize: L.point(40, 40)
        })
      }
    })
    
    this.markers = []
    
    schools.forEach(school => {
      if (school.latitude && school.longitude) {
        // Choose color based on map type and toggle settings
        let color = '#6C757D' // Default grey
        
        if (mapId === 'demand-map') {
          color = this.getDemandColor(school.demand_percentage)
        } else if (mapId === 'overlay-map') {
          color = this.getOverlayColor(school)
        } else {
          color = school.school_type_color || '#6C757D'
        }
        
        // Create custom drop marker icon with demand text
        const demandText = school.demand_percentage ? `${Math.round(school.demand_percentage)}%` : ''
        
        // Determine text color based on marker color for better contrast
        const isYellowMarker = color === '#ffc107' || color === '#ffeb3b' || color === '#ffd700'
        const textColor = isYellowMarker ? 'black' : 'white'
        const textShadow = isYellowMarker ? '1px 1px 1px rgba(255,255,255,0.8)' : '1px 1px 1px rgba(0,0,0,0.8)'
        
        const markerIcon = L.divIcon({
          className: 'custom-marker',
          html: `<div style="
            background-color: ${color};
            width: 32px;
            height: 32px;
            border-radius: 50% 50% 50% 0;
            border: 2px solid #000;
            box-shadow: 0 2px 4px rgba(0,0,0,0.3);
            transform: rotate(-45deg);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 10px;
            font-weight: bold;
            color: ${textColor};
            text-shadow: ${textShadow};
          ">${demandText}</div>`,
          iconSize: [32, 32],
          iconAnchor: [16, 32]
        })
        
        // Create marker
        const marker = L.marker([school.latitude, school.longitude], {
          icon: markerIcon
        })
        
        // Add popup
        let popupContent = `
          <div class="school-popup">
            <h6 class="mb-2">
              <a href="${school.url}" class="text-decoration-none" target="_blank">
                ${school.name}
              </a>
            </h6>
            <p class="mb-1"><strong>Typ:</strong> ${school.school_type || 'Nicht angegeben'}</p>
            <p class="mb-1"><strong>Bezirk:</strong> ${school.district || 'Nicht angegeben'}</p>
            <p class="mb-1"><strong>Trägerschaft:</strong> ${school.federal ? 'Staatlich' : 'Privat'}</p>
        `
        
        // Add demand info for all maps if available
        if (school.first_choices) {
          popupContent += `<p class="mb-1"><strong>Erstwünsche:</strong> ${school.first_choices}</p>`
        }
        if (school.available_spots) {
          popupContent += `<p class="mb-1"><strong>Verfügbare Plätze:</strong> ${school.available_spots}</p>`
        }
        if (school.available_spots && school.first_choices) {
          // Calculate percentage: (first_choices / available_spots) * 100
          const calculatedPercentage = Math.round((school.first_choices / school.available_spots) * 100)
          popupContent += `<p class="mb-1"><strong>Nachfrage:</strong> ${school.available_spots} / ${school.first_choices} (${calculatedPercentage}%)</p>`
        } else if (school.demand_percentage) {
          popupContent += `<p class="mb-1"><strong>Nachfrage:</strong> ${Math.round(school.demand_percentage)}%</p>`
        }
        
        popupContent += `</div>`
        
        marker.bindPopup(popupContent)
        this.markers.push(marker)
        
        // Add marker to cluster group
        this.markerClusterGroup.addLayer(marker)
      }
    })
    
    // Add cluster group to map
    this.map.addLayer(this.markerClusterGroup)
    
    // Update legend with actual school types from data
    this.updateLegend(schools, mapId)
    
    // Fit map to show all markers (skip if preserving zoom)
    if (this.markers.length > 0 && !this.preserveZoom) {
      this.map.fitBounds(this.markerClusterGroup.getBounds().pad(0.1))
    }
  }
  
  addLegend(mapId = 'schools-map') {
    // Create legend HTML - will be populated when schools data is loaded
    let title = 'Schultypen'
    if (mapId === 'demand-map') {
      title = 'Nachfrage'
    } else if (mapId === 'overlay-map') {
      title = 'Overlay'
    }
    let legendHtml = `<div class="map-legend"><h6>${title}</h6><div class="legend-items" id="legend-items"></div></div>`
    
    // Add legend to map (positioned in top right)
    this.legend = L.control({position: 'topright'})
    this.legend.onAdd = function(map) {
      const div = L.DomUtil.create('div', 'map-legend-control')
      div.innerHTML = legendHtml
      return div
    }
    this.legend.addTo(this.map)
  }
  
  updateLegend(schools, mapId = 'schools-map') {
    const legendItems = document.getElementById('legend-items')
    if (!legendItems) return

    let legendContent = ''

    if (mapId === 'demand-map') {
      // Demand legend
      legendContent = `
        <div class="legend-item">
          <span class="legend-color" style="background-color: #28a745;"></span>
          <span class="legend-label">&lt; 90% (Niedrig)</span>
        </div>
        <div class="legend-item">
          <span class="legend-color" style="background-color: #ffc107;"></span>
          <span class="legend-label">90-110% (Normal)</span>
        </div>
        <div class="legend-item">
          <span class="legend-color" style="background-color: #dc3545;"></span>
          <span class="legend-label">&gt; 110% (Hoch)</span>
        </div>
        <div class="legend-item">
          <span class="legend-color" style="background-color: #6C757D;"></span>
          <span class="legend-label">Keine Daten</span>
        </div>
      `
    } else if (mapId === 'overlay-map') {
      // Overlay legend - show based on selected radio button
      const selectedOverlay = document.querySelector('input[name="overlay-type"]:checked')?.value
      
      switch (selectedOverlay) {
        case 'demand':
          legendContent = `
            <div class="legend-item">
              <span class="legend-color" style="background-color: #28a745;"></span>
              <span class="legend-label">Nachfrage &lt; 90%</span>
            </div>
            <div class="legend-item">
              <span class="legend-color" style="background-color: #ffc107;"></span>
              <span class="legend-label">Nachfrage 90-110%</span>
            </div>
            <div class="legend-item">
              <span class="legend-color" style="background-color: #dc3545;"></span>
              <span class="legend-label">Nachfrage &gt; 110%</span>
            </div>
            <div class="legend-item">
              <span class="legend-color" style="background-color: #6C757D;"></span>
              <span class="legend-label">Keine Daten</span>
            </div>
          `
          break
          
        case 'students':
          legendContent = `
            <div class="legend-item">
              <span class="legend-color" style="background-color: #28a745;"></span>
              <span class="legend-label">Kleine Schule (&lt; 50 Plätze)</span>
            </div>
            <div class="legend-item">
              <span class="legend-color" style="background-color: #ffc107;"></span>
              <span class="legend-label">Mittlere Schule (50-100 Plätze)</span>
            </div>
            <div class="legend-item">
              <span class="legend-color" style="background-color: #dc3545;"></span>
              <span class="legend-label">Große Schule (&gt; 100 Plätze)</span>
            </div>
            <div class="legend-item">
              <span class="legend-color" style="background-color: #6C757D;"></span>
              <span class="legend-label">Keine Daten</span>
            </div>
          `
          break
          
        case 'ratio':
          legendContent = `
            <div class="legend-item">
              <span class="legend-color" style="background-color: #28a745;"></span>
              <span class="legend-label">Gutes Verhältnis (&gt; 1:10)</span>
            </div>
            <div class="legend-item">
              <span class="legend-color" style="background-color: #ffc107;"></span>
              <span class="legend-label">Mittleres Verhältnis (1:20)</span>
            </div>
            <div class="legend-item">
              <span class="legend-color" style="background-color: #dc3545;"></span>
              <span class="legend-label">Schlechtes Verhältnis (&lt; 1:20)</span>
            </div>
            <div class="legend-item">
              <span class="legend-color" style="background-color: #6C757D;"></span>
              <span class="legend-label">Keine Daten</span>
            </div>
          `
          break
          
        case 'school-type':
        default:
          const schoolTypeMap = new Map()
          schools.forEach(school => {
            if (school.school_type && school.school_type_color) {
              schoolTypeMap.set(school.school_type, school.school_type_color)
            }
          })
          
          schoolTypeMap.forEach((color, type) => {
            legendContent += `
              <div class="legend-item">
                <span class="legend-color" style="background-color: ${color};"></span>
                <span class="legend-label">${type}</span>
              </div>
            `
          })
          break
      }
    } else {
      // School type legend
      const schoolTypeMap = new Map()

      schools.forEach(school => {
        if (school.school_type && school.school_type_color) {
          schoolTypeMap.set(school.school_type, school.school_type_color)
        }
      })

      schoolTypeMap.forEach((color, type) => {
        legendContent += `
          <div class="legend-item">
            <span class="legend-color" style="background-color: ${color};"></span>
            <span class="legend-label">${type}</span>
          </div>
        `
      })
    }

    legendItems.innerHTML = legendContent
  }
  
  addFitBoundsButton() {
    // Add fit bounds button
    this.fitBoundsButton = L.control({position: 'topleft'})
    const self = this
    this.fitBoundsButton.onAdd = function(map) {
      const div = L.DomUtil.create('div', 'fit-bounds-control')
      div.innerHTML = '<button class="fit-bounds-btn" title="Alle Schulen anzeigen"><i class="fas fa-expand-arrows-alt"></i></button>'
      
      // Add click handler
      div.addEventListener('click', () => {
        if (self.markerClusterGroup && self.markers && self.markers.length > 0) {
          self.map.fitBounds(self.markerClusterGroup.getBounds().pad(0.1))
        }
      })
      
      return div
    }
    this.fitBoundsButton.addTo(this.map)
  }
}