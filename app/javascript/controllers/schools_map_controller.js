import { Controller } from "@hotwired/stimulus"
import "leaflet.markercluster"

export default class extends Controller {
  static targets = ["map"]
  
  connect() {
    // Listen for Bootstrap tab shown event
    const mapTab = document.getElementById('map-tab')
    const demandMapTab = document.getElementById('demand-map-tab')
    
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
      "CartoDB Light": L.tileLayer('https://{s}.basemaps.cartocdn.com/light_all/{z}/{x}/{y}{r}.png', {
        attribution: '© OpenStreetMap contributors © CARTO'
      }),
      "CartoDB Dark": L.tileLayer('https://{s}.basemaps.cartocdn.com/dark_all/{z}/{x}/{y}{r}.png', {
        attribution: '© OpenStreetMap contributors © CARTO'
      })
    }

    // Define overlay layers
    const overlayLayers = {
      "Railways (Standard)": L.tileLayer('https://tiles.openrailwaymap.org/standard/{z}/{x}/{y}.png', {
        attribution: '© OpenRailwayMap contributors',
        maxZoom: 18
      }),
      "Railways (Signal)": L.tileLayer('https://tiles.openrailwaymap.org/signals/{z}/{x}/{y}.png', {
        attribution: '© OpenRailwayMap contributors',
        maxZoom: 18
      }),
      "Railways (Maxspeed)": L.tileLayer('https://tiles.openrailwaymap.org/maxspeed/{z}/{x}/{y}.png', {
        attribution: '© OpenRailwayMap contributors',
        maxZoom: 18
      }),
      "Railways (Electrified)": L.tileLayer('https://tiles.openrailwaymap.org/electrified/{z}/{x}/{y}.png', {
        attribution: '© OpenRailwayMap contributors',
        maxZoom: 18
      }),
      "Transit Lines": L.tileLayer('https://tiles.openrailwaymap.org/transit/{z}/{x}/{y}.png', {
        attribution: '© OpenRailwayMap contributors',
        maxZoom: 18
      }),
      "Railway Names": L.tileLayer('https://tiles.openrailwaymap.org/names/{z}/{x}/{y}.png', {
        attribution: '© OpenRailwayMap contributors',
        maxZoom: 18
      }),
      "Colored Transit": L.tileLayer('https://tiles.openrailwaymap.org/colored/{z}/{x}/{y}.png', {
        attribution: '© OpenRailwayMap contributors',
        maxZoom: 18
      }),
      "Transit Routes": L.tileLayer('https://tiles.openrailwaymap.org/routes/{z}/{x}/{y}.png', {
        attribution: '© OpenRailwayMap contributors',
        maxZoom: 18
      })
    }

    // Add default base layer
    baseLayers["OpenStreetMap"].addTo(this.map)

    // Add layer control
    L.control.layers(baseLayers, overlayLayers, {
      position: 'topright',
      collapsed: false
    }).addTo(this.map)
    
    // Add legend
    this.addLegend(mapId)
    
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
  
  async loadSchoolsData(mapId = 'schools-map') {
    try {
      // Get current filter parameters from URL
      const urlParams = new URLSearchParams(window.location.search)
      const response = await fetch(`/schools.json?${urlParams.toString()}`)
      const schools = await response.json()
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
        // Choose color based on map type
        let color
        if (mapId === 'demand-map') {
          color = this.getDemandColor(school.demand_percentage)
        } else {
          color = school.school_type_color || '#6C757D'
        }
        
        // Create custom drop marker icon
        const markerIcon = L.divIcon({
          className: 'custom-marker',
          html: `<div style="
            background-color: ${color};
            width: 20px;
            height: 20px;
            border-radius: 50% 50% 50% 0;
            border: 2px solid #000;
            box-shadow: 0 2px 4px rgba(0,0,0,0.3);
            transform: rotate(-45deg);
          "></div>`,
          iconSize: [20, 20],
          iconAnchor: [10, 20]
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
        
        // Add demand info for demand map
        if (mapId === 'demand-map') {
          if (school.demand_percentage) {
            popupContent += `<p class="mb-1"><strong>Nachfrage:</strong> ${school.demand_percentage}%</p>`
          } else {
            popupContent += `<p class="mb-1"><strong>Nachfrage:</strong> Keine Daten</p>`
          }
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
    
    // Fit map to show all markers
    if (this.markers.length > 0) {
      this.map.fitBounds(this.markerClusterGroup.getBounds().pad(0.1))
    }
  }
  
  addLegend(mapId = 'schools-map') {
    // Create legend HTML - will be populated when schools data is loaded
    const title = mapId === 'demand-map' ? 'Nachfrage' : 'Schultypen'
    let legendHtml = `<div class="map-legend"><h6>${title}</h6><div class="legend-items" id="legend-items"></div></div>`
    
    // Add legend to map (positioned to avoid layer controls)
    this.legend = L.control({position: 'bottomright'})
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