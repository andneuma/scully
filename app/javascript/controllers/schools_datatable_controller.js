import { Controller } from "@hotwired/stimulus"
import "jquery"
import "datatables.net"

export default class extends Controller {
  connect() {
    this.initializeDataTable()
  }

  initializeDataTable() {
    // Check if DataTable is already initialized
    if (window.$.fn.DataTable.isDataTable(this.element)) {
      return
    }

    const table = window.$(this.element).DataTable({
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
}