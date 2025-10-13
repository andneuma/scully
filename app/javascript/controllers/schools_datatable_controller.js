import { Controller } from "@hotwired/stimulus"
import "jquery"
import "datatables.net"

export default class extends Controller {
  static targets = ["federalFilter", "schoolTypeFilter", "districtFilter", "filterBar", "contentArea", "filterToggle"]

  connect() {
    this.table = null
    this.allSchools = []
    this.filteredSchools = []
    this.filterState = {
      federal: '',
      schoolType: [],
      district: []
    }
    this.filterSectionsVisible = {
      'federal': true,
      'school-type': true,
      'district': true
    }
    this.filterBarVisible = true
    this.initializeDataTable()
    this.initializeColumnToggles()
  }

  initializeDataTable() {
    const tableElement = document.getElementById('schools-table')
    
    // Check if DataTable is already initialized
    if (window.$.fn.DataTable.isDataTable(tableElement)) {
      return
    }

    // Get current locale from HTML lang attribute or default to 'en'
    const currentLocale = document.documentElement.lang || 'en'
    const languageUrl = `/dataTables/${currentLocale}.json`
    
    this.table = window.$(tableElement).DataTable({
      language: {
        url: languageUrl,
        search: ""
      },
      ajax: {
        url: '/schools.json',
        type: 'GET',
        dataType: 'json',
        dataSrc: (json) => {
          // Store all schools data for filtering
          this.allSchools = json.schools || []
          this.filteredSchools = [...this.allSchools]
          
          // Populate filter dropdowns
          this.populateFilterOptions(json.filter_options)
          
          return this.filteredSchools
        },
        error: function(xhr, status, error) {
          console.error('DataTable AJAX error:', error)
          console.error('Response:', xhr.responseText)
        }
      },
      createdRow: (row, data, dataIndex) => {
        // Add click handler for expand/collapse
        const expandIcon = row.querySelector('.expand-icon')
        if (expandIcon) {
          expandIcon.addEventListener('click', (e) => {
            e.preventDefault()
            e.stopPropagation()
            this.toggleChildRow(row, data, dataIndex)
          })
        }
      },
          columns: [
            {
              data: 'subscription_status',
              width: '3%',
              orderable: false,
              searchable: false,
              render: (data, type, row) => {
                if (data === 'subscribed') {
                  return '<i class="fas fa-star text-warning" style="cursor: pointer;" title="Subscribed"></i>'
                } else {
                  return '<i class="far fa-star text-muted" style="cursor: pointer;" title="Not subscribed"></i>'
                }
              }
            },
            {
              data: 'name',
              width: '22%',
      render: (data, type, row) => {
        const expandIcon = `<i class="fas fa-chevron-right expand-icon me-2" style="cursor: pointer; color: #6c757d;"></i>`
        return `${expandIcon}<a href="/schools/${row.id}" target="_blank">${data}</a>`
      }
            },
            { data: 'district', width: '12%' },
            { data: 'school_types', width: '15%' },
            { data: 'address', width: '20%' },
            { data: 'federal_text', width: '8%' },
            { 
              data: 'students_count',
              width: '6%',
              className: 'text-center',
              render: (data, type, row) => {
                return data ? data.toLocaleString() : '-'
              }
            },
            { 
              data: 'teachers_count',
              width: '6%',
              className: 'text-center',
              render: (data, type, row) => {
                return data ? data.toLocaleString() : '-'
              }
            },
            { 
              data: 'demand',
              width: '6%',
              className: 'text-center',
              render: (data, type, row) => {
                return data ? `${data}%` : '-'
              }
            },
            { 
              data: 'open_house_date',
              width: '8%',
              className: 'text-center',
              render: (data, type, row) => {
                return data ? new Date(data).toLocaleDateString('de-DE') : '-'
              }
            }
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

    // Set search placeholder after DataTable is initialized
    setTimeout(() => {
      const searchInput = document.querySelector('input[id^="dt-search"]')
      if (searchInput) {
        // Get current locale from HTML lang attribute or default to 'en'
        const currentLocale = document.documentElement.lang || 'en'
        const searchPlaceholder = currentLocale === 'de' ? 'Suchen...' : 'Search...'
        searchInput.placeholder = searchPlaceholder
      }
    }, 500)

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
          'federal': 4,
          'students_count': 5,
          'teachers_count': 6,
          'demand': 7,
          'open_house_date': 8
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
    
        // Default visibility - only show Name, District, and School Type by default
        return {
          district: true,
          school_types: true,
          address: false,
          federal: false,
          students_count: false,
          teachers_count: false,
          demand: false,
          open_house_date: false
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

      // Filter methods
      populateFilterOptions(filterOptions) {
        if (!filterOptions) return

        // Populate school type filter (checkboxes)
        if (this.hasSchoolTypeFilterTarget && filterOptions.school_types) {
          const schoolTypeContainer = this.schoolTypeFilterTarget
          // Clear existing checkboxes
          schoolTypeContainer.innerHTML = ''
          
          filterOptions.school_types.forEach(type => {
            const div = document.createElement('div')
            div.className = 'form-check'
            div.innerHTML = `
              <input class="form-check-input" type="checkbox" value="${type}" id="school-type-${type}" data-action="change->schools-datatable#filterBySchoolType">
              <label class="form-check-label" for="school-type-${type}">
                ${type}
              </label>
            `
            schoolTypeContainer.appendChild(div)
          })
          
          // Auto-collapse if more than 5 items
          if (filterOptions.school_types.length > 5) {
            this.autoCollapseSection('school-type')
          }
        }

        // Populate district filter (checkboxes)
        if (this.hasDistrictFilterTarget && filterOptions.districts) {
          const districtContainer = this.districtFilterTarget
          // Clear existing checkboxes
          districtContainer.innerHTML = ''
          
          filterOptions.districts.forEach(district => {
            const div = document.createElement('div')
            div.className = 'form-check'
            div.innerHTML = `
              <input class="form-check-input" type="checkbox" value="${district}" id="district-${district}" data-action="change->schools-datatable#filterByDistrict">
              <label class="form-check-label" for="district-${district}">
                ${district}
              </label>
            `
            districtContainer.appendChild(div)
          })
          
          // Auto-collapse if more than 5 items
          if (filterOptions.districts.length > 5) {
            this.autoCollapseSection('district')
          }
        }
      }

  filterByFederal(event) {
    this.filterState.federal = event.target.value
    this.applyFilters()
  }

  filterBySchoolType(event) {
    // Get all checked checkboxes for school type
    const checkedBoxes = this.schoolTypeFilterTarget.querySelectorAll('input[type="checkbox"]:checked')
    this.filterState.schoolType = Array.from(checkedBoxes).map(checkbox => checkbox.value)
    this.applyFilters()
  }

  filterByDistrict(event) {
    // Get all checked checkboxes for district
    const checkedBoxes = this.districtFilterTarget.querySelectorAll('input[type="checkbox"]:checked')
    this.filterState.district = Array.from(checkedBoxes).map(checkbox => checkbox.value)
    this.applyFilters()
  }

  applyFilters() {
    // Filter the schools based on current filter state
    this.filteredSchools = this.allSchools.filter(school => {
      // Federal filter
      if (this.filterState.federal && school.federal_text !== this.filterState.federal) {
        return false
      }
      
      // School type filter (multi-select)
      if (this.filterState.schoolType.length > 0) {
        const schoolHasSelectedType = this.filterState.schoolType.some(selectedType => 
          school.school_types.includes(selectedType)
        )
        if (!schoolHasSelectedType) {
          return false
        }
      }
      
      // District filter (multi-select)
      if (this.filterState.district.length > 0) {
        if (!this.filterState.district.includes(school.district)) {
          return false
        }
      }
      
      return true
    })


    // Update DataTable with filtered data
    if (this.table) {
      this.table.clear()
      this.table.rows.add(this.filteredSchools)
      this.table.draw()
    }

        // Dispatch event for map integration
        const event = new CustomEvent('schoolsFiltered', { 
          detail: { 
            schools: this.filteredSchools,
            filterState: this.filterState
          } 
        })
        this.element.dispatchEvent(event)
  }

  clearFilters() {
    // Reset filter state
    this.filterState = {
      federal: '',
      schoolType: [],
      district: []
    }

    // Reset filter radio buttons
    if (this.hasFederalFilterTarget) {
      // Check the "Alle" (all) radio button to reset federal filter
      const allRadio = this.federalFilterTarget.querySelector('input[type="radio"][value=""]')
      if (allRadio) {
        // Use click to trigger the change event as well
        allRadio.click()
      }
    }
    if (this.hasSchoolTypeFilterTarget) {
      // Uncheck all checkboxes
      this.schoolTypeFilterTarget.querySelectorAll('input[type="checkbox"]').forEach(checkbox => {
        checkbox.checked = false
      })
    }
    if (this.hasDistrictFilterTarget) {
      // Uncheck all checkboxes
      this.districtFilterTarget.querySelectorAll('input[type="checkbox"]').forEach(checkbox => {
        checkbox.checked = false
      })
    }

    // Apply filters (will show all schools)
    this.applyFilters()
  }

  // Tab switching methods
  switchToTable() {
    // Ensure DataTable is visible and properly sized
    if (this.table) {
      // Trigger DataTable to recalculate its size
      setTimeout(() => {
        this.table.columns.adjust().draw()
      }, 100)
    }
  }

      switchToMap() {
        // Dispatch initial schoolsFiltered event to initialize map with current filtered schools
        const event = new CustomEvent('schoolsFiltered', { 
          detail: { 
            schools: this.filteredSchools,
            filterState: this.filterState
          } 
        })
        this.element.dispatchEvent(event)
      }

      // Filter section toggle functionality
      toggleFilterSection(event) {
        const section = event.currentTarget.dataset.filterSection
        this.filterSectionsVisible[section] = !this.filterSectionsVisible[section]
        
        let container
        if (section === 'federal') {
          container = document.querySelector('[data-schools-datatable-target="federalFilter"]')
        } else {
          container = document.querySelector(`#${section === 'school-type' ? 'school-type' : 'district'}-checkboxes`).parentElement
        }
        const icon = event.currentTarget.querySelector('.filter-toggle-icon')
        
        if (this.filterSectionsVisible[section]) {
          container.style.display = 'block'
          icon.className = 'fas fa-chevron-up filter-toggle-icon'
        } else {
          container.style.display = 'none'
          icon.className = 'fas fa-chevron-down filter-toggle-icon'
        }
      }

      // Auto-collapse section if it has more than 5 items
      autoCollapseSection(section) {
        this.filterSectionsVisible[section] = false
        
        let container
        if (section === 'federal') {
          container = document.querySelector('[data-schools-datatable-target="federalFilter"]')
        } else {
          container = document.querySelector(`#${section === 'school-type' ? 'school-type' : 'district'}-checkboxes`).parentElement
        }
        const header = document.querySelector(`[data-filter-section="${section}"]`)
        const icon = header.querySelector('.filter-toggle-icon')
        
        container.style.display = 'none'
        icon.className = 'fas fa-chevron-down filter-toggle-icon'
      }

      // Toggle filter bar visibility
      toggleFilterBar() {
        this.filterBarVisible = !this.filterBarVisible
        
        if (this.filterBarVisible) {
          // Show filter bar
          this.filterBarTarget.style.display = 'block'
          this.filterBarTarget.classList.remove('d-none')
          this.contentAreaTarget.classList.remove('col-12')
          this.contentAreaTarget.classList.add('col-md-9')
          this.filterToggleTarget.innerHTML = '<i class="fas fa-filter me-2"></i>Filter'
        } else {
          // Hide filter bar
          this.filterBarTarget.style.display = 'none'
          this.filterBarTarget.classList.add('d-none')
          this.contentAreaTarget.classList.remove('col-md-9')
          this.contentAreaTarget.classList.add('col-12')
          this.filterToggleTarget.innerHTML = '<i class="fas fa-filter me-2"></i>Filter anzeigen'
        }
      }

      // Child row functionality
      toggleChildRow(row, data, dataIndex) {
        const tr = window.$(row)
        const expandIcon = row.querySelector('.expand-icon')
        
        if (tr.next().hasClass('child-row')) {
          // Collapse
          tr.next().remove()
          expandIcon.classList.remove('fa-chevron-down')
          expandIcon.classList.add('fa-chevron-right')
        } else {
          // Expand
          const childRow = this.createChildRow(data)
          tr.after(childRow)
          expandIcon.classList.remove('fa-chevron-right')
          expandIcon.classList.add('fa-chevron-down')
        }
      }

      createChildRow(data) {
        const generalData = this.createGeneralDataSection(data)
        const peopleData = this.createPeopleDataSection(data)
        const statsData = this.createStatsDataSection(data)
        
        // Get translations from data attributes
        const generalDataTitle = this.element.dataset.childRowsGeneralData || 'General Data'
        const peopleAtSchoolTitle = this.element.dataset.childRowsPeopleAtSchool || 'People at School'
        const statsTitle = this.element.dataset.childRowsStats || 'Stats'
        
        return window.$(
          `<tr class="child-row mt-3">
            <td colspan="10">
              <div class="container-fluid p-3">
                <div class="row mt-3">
                  <div class="col-md-4">
                    <h6 class="text-primary mb-3"><i class="fas fa-info-circle"></i>${generalDataTitle}</h6>
                    ${generalData}
                  </div>
                  <div class="col-md-4">
                    <h6 class="text-success mb-3"><i class="fas fa-people-roof"></i>${peopleAtSchoolTitle}</h6>
                    ${peopleData}
                  </div>
                  <div class="col-md-4">
                    <h6 class="text-info mb-3"><i class="fas fa-chart-line"></i>${statsTitle}</h6>
                    ${statsData}
                  </div>
                </div>
              </div>
            </td>
          </tr>`
        )
      }

      createGeneralDataSection(data) {
        // Get translations
        const schoolNumberLabel = this.element.dataset.childRowsSchoolNumber || 'School Number'
        const degreesLabel = this.element.dataset.childRowsDegrees || 'Degrees'
        const federalStatusLabel = this.element.dataset.childRowsFederalStatus || 'Ownership'
        
        const schoolNumber = data.berlin_school_id ? `<p class="mt-3"><strong>${schoolNumberLabel}:</strong> ${data.berlin_school_id}</p>` : ''
        const degrees = this.getPossibleDegrees(data)
        const traegerschaft = `<p><strong>${federalStatusLabel}:</strong> ${data.federal_text}</p>`
        
        return `
          ${schoolNumber}
          ${degrees}
          ${traegerschaft}
        `
      }

      createPeopleDataSection(data) {
        // Get translations
        const studentsLabel = this.element.dataset.childRowsStudents || 'Students'
        const teachersLabel = this.element.dataset.childRowsTeachers || 'Teachers'
        const notAvailableLabel = this.element.dataset.childRowsNotAvailable || 'Not available'
        
        const students = data.students_count ? `<p class="mt-3"><strong>${studentsLabel}:</strong> ${data.students_count.toLocaleString()}</p>` : `<p class="mt-3"><strong>${studentsLabel}:</strong> ${notAvailableLabel}</p>`
        const teachers = data.teachers_count ? `<p><strong>${teachersLabel}:</strong> ${data.teachers_count.toLocaleString()}</p>` : `<p><strong>${teachersLabel}:</strong> ${notAvailableLabel}</p>`
        
        return `${students}${teachers}`
      }

      createStatsDataSection(data) {
        // Get translations
        const demandLabel = this.element.dataset.childRowsDemand || 'Demand'
        const openHouseLabel = this.element.dataset.childRowsOpenHouse || 'Open House'
        const notAvailableLabel = this.element.dataset.childRowsNotAvailable || 'Not available'
        const notScheduledLabel = this.element.dataset.childRowsNotScheduled || 'Not scheduled'
        
        const demand = data.demand ? `<p class="mt-3"><strong>${demandLabel}:</strong> ${data.demand}%</p>` : `<p class="mt-3"><strong>${demandLabel}:</strong> ${notAvailableLabel}</p>`
        
        let openHouse = `<p><strong>${openHouseLabel}:</strong> ${notScheduledLabel}</p>`
        if (data.open_house_date) {
          const date = new Date(data.open_house_date)
          const day = String(date.getDate()).padStart(2, '0')
          const month = String(date.getMonth() + 1).padStart(2, '0')
          const year = date.getFullYear()
          openHouse = `<p><strong>${openHouseLabel}:</strong> ${day}.${month}.${year}</p>`
        }
        
        return `${demand}${openHouse}`
      }

      getPossibleDegrees(data) {
        // Get translations
        const degreesLabel = this.element.dataset.childRowsDegrees || 'Degrees'
        
        // Map school types to their possible degree abbreviations
        // Based on German school system reality
        const schoolTypeDegrees = {
          'Gymnasium': ['MSA', 'EBBR', 'BBR', 'Abitur'],
          'Integrierte Sekundarschule (ISS)': ['MSA', 'EBBR', 'BBR', 'Abitur'],
          'Gemeinschaftsschule': ['MSA', 'EBBR', 'BBR', 'Abitur'],
          'Grundschule': ['BOA'],
          'Förderschule': ['BOA'],
          'Berufliches Gymnasium': ['Abitur', 'Fachhochschulreife'],
          'Berufsoberschule': ['Abitur', 'Fachhochschulreife'],
          'Fachoberschule': ['Fachhochschulreife'],
          'Berufsschule': ['BBR'],
          'Berufsfachschule': ['MSA', 'EBBR'],
          'Freie Waldorfschule': ['Abitur', 'MSA']
        }
        
        // Get school types from the data
        const schoolTypes = data.school_types ? data.school_types.split(', ') : []
        
        // Collect all possible degrees for this school's types
        const allDegrees = new Set()
        schoolTypes.forEach(schoolType => {
          const degrees = schoolTypeDegrees[schoolType] || []
          degrees.forEach(degree => allDegrees.add(degree))
        })
        
        // If no specific degrees found, show a generic message
        if (allDegrees.size === 0) {
          return `<p><strong>${degreesLabel}:</strong> Nicht verfügbar</p>`
        }
        
        // Convert set to array and join with commas
        const degreesList = Array.from(allDegrees).join(', ')
        return `<p><strong>${degreesLabel}:</strong> ${degreesList}</p>`
      }
    }