import { Controller } from "@hotwired/stimulus"
import "jquery"
import "datatables.net"

export default class extends Controller {
  connect() {
    this.table = null
    this.initializeDataTable()
    this.initializeColumnToggles()
  }

  initializeDataTable() {
    const tableElement = document.getElementById('schools-table')
    
    // Check if DataTable is already initialized
    if (window.$.fn.DataTable.isDataTable(tableElement)) {
      return
    }

    this.table = window.$(tableElement).DataTable({
      ajax: {
        url: '/schools',
        type: 'GET',
        dataType: 'json',
        dataSrc: function(json) {
          console.log('AJAX response:', json)
          return json
        },
        error: function(xhr, status, error) {
          console.error('DataTable AJAX error:', error)
          console.error('Response:', xhr.responseText)
        }
      },
      columns: [
        { 
          data: 'name',
          render: (data, type, row) => {
            return `<a href="/schools/${row.id}" target="_blank">${data}</a>`
          }
        },
        { data: 'district' },
        { data: 'school_types' },
        { data: 'address' },
        { data: 'federal_text' }
      ],
      pageLength: 25,
      searching: true,
      ordering: true,
      responsive: true,
      language: this.getLanguageConfig(),
      processing: true,
      serverSide: false,
      debug: false
    })
  }


  getLanguageConfig() {
    const isGerman = document.documentElement.lang === 'de'
    
    if (isGerman) {
      return {
        processing: "Verarbeitung läuft...",
        search: "Suchen:",
        lengthMenu: "_MENU_ Einträge anzeigen",
        info: "_START_ bis _END_ von _TOTAL_ Einträgen",
        infoEmpty: "Keine Einträge vorhanden",
        infoFiltered: "(gefiltert von _MAX_ Einträgen)",
        infoPostFix: "",
        loadingRecords: "Lädt...",
        zeroRecords: "Keine passenden Einträge gefunden",
        emptyTable: "Keine Daten in der Tabelle verfügbar",
        paginate: {
          first: "Erste",
          previous: "Zurück",
          next: "Weiter",
          last: "Letzte"
        },
        aria: {
          sortAscending: ": aktivieren, um Spalte aufsteigend zu sortieren",
          sortDescending: ": aktivieren, um Spalte absteigend zu sortieren"
        }
      }
    } else {
      return {
        processing: "Processing...",
        search: "Search:",
        lengthMenu: "Show _MENU_ entries",
        info: "_START_ to _END_ of _TOTAL_ entries",
        infoEmpty: "Showing 0 to 0 of 0 entries",
        infoFiltered: "(filtered from _MAX_ total entries)",
        infoPostFix: "",
        loadingRecords: "Loading...",
        zeroRecords: "No matching records found",
        emptyTable: "No data available in table",
        paginate: {
          first: "First",
          previous: "Previous",
          next: "Next",
          last: "Last"
        },
        aria: {
          sortAscending: ": activate to sort column ascending",
          sortDescending: ": activate to sort column descending"
        }
      }
    }
  }

  initializeColumnToggles() {
    // Load saved column visibility from localStorage
    const savedVisibility = this.getSavedColumnVisibility()
    
    // Apply saved settings to checkboxes (look in the entire document since dropdown is outside table)
    Object.keys(savedVisibility).forEach(column => {
      const checkbox = document.querySelector(`input[data-column="${column}"]`)
      if (checkbox) {
        checkbox.checked = savedVisibility[column]
      }
    })

    // Apply saved settings to DataTable when it's ready
    if (this.table) {
      this.applyColumnVisibility(savedVisibility)
    } else {
      // Wait for DataTable to be initialized
      setTimeout(() => {
        if (this.table) {
          this.applyColumnVisibility(savedVisibility)
        }
      }, 100)
    }
  }

  toggleColumn(event) {
    const checkbox = event.target
    const column = checkbox.dataset.column
    const isVisible = checkbox.checked

    // Wait for table to be ready if not available yet
    if (!this.table) {
      setTimeout(() => {
        this.toggleColumn(event)
      }, 100)
      return
    }

    const columnIndex = this.getColumnIndex(column)
    if (columnIndex !== -1) {
      this.table.column(columnIndex).visible(isVisible)
    }

    // Save to localStorage
    this.saveColumnVisibility(column, isVisible)
  }

  getColumnIndex(column) {
    const columnMap = {
      'name': 0,
      'district': 1,
      'school_types': 2,
      'address': 3,
      'federal': 4
    }
    return columnMap[column] || -1
  }

  applyColumnVisibility(visibility) {
    if (!this.table) return

    Object.keys(visibility).forEach(column => {
      const columnIndex = this.getColumnIndex(column)
      if (columnIndex !== -1) {
        this.table.column(columnIndex).visible(visibility[column])
      }
    })
  }

  getSavedColumnVisibility() {
    try {
      const saved = localStorage.getItem('schools_table_column_visibility')
      if (saved) {
        return JSON.parse(saved)
      }
    } catch (e) {
      console.warn('Failed to load column visibility from localStorage:', e)
    }
    
    // Default visibility - all columns visible except name is always visible
    return {
      district: true,
      school_types: true,
      address: true,
      federal: true
    }
  }

  saveColumnVisibility(column, isVisible) {
    try {
      const current = this.getSavedColumnVisibility()
      current[column] = isVisible
      localStorage.setItem('schools_table_column_visibility', JSON.stringify(current))
    } catch (e) {
      console.warn('Failed to save column visibility to localStorage:', e)
    }
  }
}