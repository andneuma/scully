import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["table"]
  static values = { 
    dataUrl: String,
    searchTerm: String,
    sortField: String,
    sortDirection: String
  }

  connect() {
    this.initializeTabulator()
  }

  initializeTabulator() {
    // Wait for Tabulator to be available
    if (typeof window.Tabulator === 'undefined') {
      console.error('Tabulator is not loaded')
      return
    }
    
    this.table = new window.Tabulator(this.element, {
      ajaxURL: this.dataUrlValue || "/schools.tabulator",
      ajaxConfig: "GET",
      layout: "fitColumns",
      height: "600px",
      pagination: "local",
      paginationSize: 25,
      paginationSizeSelector: [10, 25, 50, 100],
      movableColumns: true,
      resizableRows: true,
      selectable: false,
      columns: [
        {
          title: "",
          field: "expand",
          width: 30,
          formatter: "tickCross",
          cellClick: (e, cell) => {
            this.toggleRowDetails(cell.getRow())
          }
        },
        {
          title: "Name",
          field: "name",
          sorter: "string",
          formatter: (cell, formatterParams) => {
            const value = cell.getValue()
            const url = cell.getRow().getData().url
            return `<a href="${url}" target="_blank" class="text-decoration-none">${value}</a>`
          }
        },
        {
          title: "Bezirk",
          field: "district",
          sorter: "string",
          width: 120
        },
        {
          title: "Schultyp",
          field: "school_type",
          sorter: "string",
          width: 150,
          formatter: (cell, formatterParams) => {
            const value = cell.getValue()
            const color = cell.getRow().getData().school_type_color
            if (value && color) {
              return `<span class="badge" style="background-color: ${color}; color: white;">${value}</span>`
            }
            return value || "k.A."
          }
        },
        {
          title: "Trägerschaft",
          field: "federal",
          sorter: "string",
          width: 120
        },
        {
          title: "Schüler*innen",
          field: "students_count",
          sorter: "number",
          width: 120,
          formatter: (cell, formatterParams) => {
            const value = cell.getValue()
            return value ? value.toLocaleString() : "k.A."
          }
        },
        {
          title: "Nachfrage %",
          field: "demand_ratio",
          sorter: "number",
          width: 120,
          formatter: (cell, formatterParams) => {
            const value = cell.getValue()
            if (value) {
              const colorClass = value >= 100 ? 'text-danger' : value >= 80 ? 'text-warning' : 'text-success'
              return `<span class="${colorClass}">${value}%</span>`
            }
            return "k.A."
          }
        }
      ],
      rowFormatter: (row) => {
        // Add expandable row functionality
        const data = row.getData()
        if (data._expanded) {
          row.getElement().classList.add("expanded")
        }
      }
    })

    // Handle search
    if (this.searchTermValue) {
      this.table.setFilter("name", "like", this.searchTermValue)
    }

    // Handle sorting
    if (this.sortFieldValue && this.sortDirectionValue) {
      this.table.setSort(this.sortFieldValue, this.sortDirectionValue)
    }
  }

  toggleRowDetails(row) {
    const data = row.getData()
    const isExpanded = data._expanded || false
    
    if (isExpanded) {
      this.collapseRow(row)
    } else {
      this.expandRow(row)
    }
  }

  expandRow(row) {
    const data = row.getData()
    data._expanded = true
    
    // Create detailed content
    const detailsHtml = this.createRowDetailsHtml(data)
    
    // Add details row
    const detailsRow = row.getTable().addRow({
      _details: true,
      _parentId: data.id,
      details: detailsHtml
    }, false, row.getPosition() + 1)
    
    // Update expand icon
    const expandCell = row.getCell("expand")
    expandCell.setValue(true)
    
    // Add expanded class
    row.getElement().classList.add("expanded")
  }

  collapseRow(row) {
    const data = row.getData()
    data._expanded = false
    
    // Remove details row
    const table = row.getTable()
    const allRows = table.getRows()
    
    allRows.forEach(tableRow => {
      const rowData = tableRow.getData()
      if (rowData._details && rowData._parentId === data.id) {
        tableRow.delete()
      }
    })
    
    // Update expand icon
    const expandCell = row.getCell("expand")
    expandCell.setValue(false)
    
    // Remove expanded class
    row.getElement().classList.remove("expanded")
  }

  createRowDetailsHtml(data) {
    return `
      <div class="p-3 bg-light rounded">
        <div class="row">
          <div class="col-md-4">
            <h6 class="mb-3">
              <i class="fas fa-graduation-cap me-2"></i>
              Weitere Informationen
            </h6>
            <div class="mb-2">
              <span class="text-muted me-2">Adresse:</span>
              <span>${data.address || 'k.A.'}</span>
            </div>
            <div class="mb-2">
              <span class="text-muted me-2">Schultyp:</span>
              ${data.school_type ? `<span class="badge" style="background-color: ${data.school_type_color}; color: white;">${data.school_type}</span>` : 'k.A.'}
            </div>
            <div class="mb-2">
              <span class="text-muted me-2">Abschlüsse:</span>
              <span>${data.degrees || 'k.A.'}</span>
            </div>
            <div class="mb-2">
              <span class="text-muted me-2">Trägerschaft:</span>
              <span>${data.federal}</span>
            </div>
          </div>
          <div class="col-md-4">
            <h6 class="mb-3">
              <i class="fas fa-users me-2"></i>
              Schulgröße
            </h6>
            <div class="mb-2">
              <span class="text-muted me-2">Schüler*innen (gesamt):</span>
              <span>${data.students_count ? data.students_count.toLocaleString() : 'k.A.'}</span>
            </div>
            <div class="mb-2">
              <span class="text-muted me-2">Lehrer*innen (gesamt):</span>
              <span>${data.teachers_count ? data.teachers_count.toLocaleString() : 'k.A.'}</span>
            </div>
            <div class="mb-2">
              <span class="text-muted me-2">Verhältnis:</span>
              <span>${data.student_teacher_ratio || 'k.A.'}</span>
            </div>
          </div>
          <div class="col-md-4">
            <h6 class="mb-3">
              <i class="fas fa-chart-line me-2"></i>
              Nachfrage
            </h6>
            <div class="mb-2">
              <span class="text-muted me-2">Verfügbare Plätze:</span>
              <span>${data.available_spots || 'k.A.'}</span>
            </div>
            <div class="mb-2">
              <span class="text-muted me-2">Erstwünsche:</span>
              <span>${data.first_choices || 'k.A.'}</span>
            </div>
            <div class="mb-2">
              <span class="text-muted me-2">Nachfrage (%):</span>
              <span>${data.demand_ratio ? `${data.demand_ratio}%` : 'k.A.'}</span>
            </div>
          </div>
        </div>
      </div>
    `
  }

  // Method to update data when filters change
  updateData(newData) {
    if (this.table) {
      this.table.setData(newData)
    }
  }

  // Method to apply search filter
  applySearch(searchTerm) {
    if (this.table) {
      this.table.setFilter("name", "like", searchTerm)
    }
  }

  // Method to apply sorting
  applySort(field, direction) {
    if (this.table) {
      this.table.setSort(field, direction)
    }
  }

}
