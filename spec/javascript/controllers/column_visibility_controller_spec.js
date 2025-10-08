import { Application } from "@hotwired/stimulus"
import ColumnVisibilityController from "controllers/column_visibility_controller"

describe("ColumnVisibilityController", () => {
  let application
  let controller
  let container

  beforeEach(() => {
    // Setup DOM
    document.body.innerHTML = `
      <div data-controller="column-visibility">
        <input type="checkbox" data-column="name" data-target="column-visibility.checkbox" checked>
        <input type="checkbox" data-column="district" data-target="column-visibility.checkbox" checked>
        <input type="checkbox" data-column="type" data-target="column-visibility.checkbox" checked>
        <input type="checkbox" data-column="federal" data-target="column-visibility.checkbox">
        <input type="checkbox" data-column="students" data-target="column-visibility.checkbox">
        <input type="checkbox" data-column="teachers" data-target="column-visibility.checkbox">
        <input type="checkbox" data-column="demand" data-target="column-visibility.checkbox">
        
        <table>
          <thead>
            <tr>
              <th class="column-name">Name</th>
              <th class="column-district">District</th>
              <th class="column-type">Type</th>
              <th class="column-federal d-none">Federal</th>
              <th class="column-students d-none">Students</th>
              <th class="column-teachers d-none">Teachers</th>
              <th class="column-demand d-none">Demand</th>
            </tr>
          </thead>
          <tbody>
            <tr>
              <td class="column-name">School 1</td>
              <td class="column-district">Mitte</td>
              <td class="column-type">Gymnasium</td>
              <td class="column-federal d-none">State</td>
              <td class="column-students d-none">100</td>
              <td class="column-teachers d-none">10</td>
              <td class="column-demand d-none">50%</td>
            </tr>
          </tbody>
        </table>
      </div>
    `

    // Setup Stimulus
    application = Application.start()
    application.register("column-visibility", ColumnVisibilityController)
    
    // Get controller instance
    const element = document.querySelector('[data-controller="column-visibility"]')
    controller = application.getControllerForElementAndIdentifier(element, "column-visibility")
  })

  afterEach(() => {
    application.stop()
    document.body.innerHTML = ""
    localStorage.clear()
  })

  describe("initialization", () => {
    it("connects successfully", () => {
      expect(controller).toBeDefined()
    })

    it("initializes column states on connect", () => {
      // Default columns should be visible
      expect(document.querySelector('.column-name').classList.contains('d-none')).toBe(false)
      expect(document.querySelector('.column-district').classList.contains('d-none')).toBe(false)
      expect(document.querySelector('.column-type').classList.contains('d-none')).toBe(false)
      
      // Additional columns should be hidden
      expect(document.querySelector('.column-federal').classList.contains('d-none')).toBe(true)
      expect(document.querySelector('.column-students').classList.contains('d-none')).toBe(true)
      expect(document.querySelector('.column-teachers').classList.contains('d-none')).toBe(true)
      expect(document.querySelector('.column-demand').classList.contains('d-none')).toBe(true)
    })
  })

  describe("column toggling", () => {
    it("shows column when checkbox is checked", () => {
      const federalCheckbox = document.querySelector('[data-column="federal"]')
      const federalHeader = document.querySelector('.column-federal')
      const federalCell = document.querySelector('td.column-federal')
      
      federalCheckbox.checked = true
      federalCheckbox.dispatchEvent(new Event('change'))
      
      expect(federalHeader.classList.contains('d-none')).toBe(false)
      expect(federalCell.classList.contains('d-none')).toBe(false)
    })

    it("hides column when checkbox is unchecked", () => {
      const nameCheckbox = document.querySelector('[data-column="name"]')
      const nameHeader = document.querySelector('.column-name')
      const nameCell = document.querySelector('td.column-name')
      
      nameCheckbox.checked = false
      nameCheckbox.dispatchEvent(new Event('change'))
      
      expect(nameHeader.classList.contains('d-none')).toBe(true)
      expect(nameCell.classList.contains('d-none')).toBe(true)
    })

    it("prevents unchecking the last remaining column", () => {
      // Uncheck all but one column
      const nameCheckbox = document.querySelector('[data-column="name"]')
      const districtCheckbox = document.querySelector('[data-column="district"]')
      
      districtCheckbox.checked = false
      districtCheckbox.dispatchEvent(new Event('change'))
      
      // Try to uncheck the last remaining column
      nameCheckbox.checked = false
      nameCheckbox.dispatchEvent(new Event('change'))
      
      // Should remain checked
      expect(nameCheckbox.checked).toBe(true)
      expect(document.querySelector('.column-name').classList.contains('d-none')).toBe(false)
    })
  })

  describe("localStorage persistence", () => {
    it("saves column states to localStorage", () => {
      const federalCheckbox = document.querySelector('[data-column="federal"]')
      
      federalCheckbox.checked = true
      federalCheckbox.dispatchEvent(new Event('change'))
      
      const savedStates = JSON.parse(localStorage.getItem('schools_column_visibility'))
      expect(savedStates.federal).toBe(true)
    })

    it("restores column states from localStorage", () => {
      // Set up localStorage
      const columnStates = {
        name: true,
        district: false,
        type: true,
        federal: true,
        students: false,
        teachers: false,
        demand: false
      }
      localStorage.setItem('schools_column_visibility', JSON.stringify(columnStates))
      
      // Create new controller instance to test restoration
      document.body.innerHTML = `
        <div data-controller="column-visibility">
          <input type="checkbox" data-column="name" data-target="column-visibility.checkbox">
          <input type="checkbox" data-column="district" data-target="column-visibility.checkbox">
          <input type="checkbox" data-column="type" data-target="column-visibility.checkbox">
          <input type="checkbox" data-column="federal" data-target="column-visibility.checkbox">
          <input type="checkbox" data-column="students" data-target="column-visibility.checkbox">
          <input type="checkbox" data-column="teachers" data-target="column-visibility.checkbox">
          <input type="checkbox" data-column="demand" data-target="column-visibility.checkbox">
          
          <table>
            <thead>
              <tr>
                <th class="column-name">Name</th>
                <th class="column-district">District</th>
                <th class="column-type">Type</th>
                <th class="column-federal">Federal</th>
                <th class="column-students">Students</th>
                <th class="column-teachers">Teachers</th>
                <th class="column-demand">Demand</th>
              </tr>
            </thead>
            <tbody>
              <tr>
                <td class="column-name">School 1</td>
                <td class="column-district">Mitte</td>
                <td class="column-type">Gymnasium</td>
                <td class="column-federal">State</td>
                <td class="column-students">100</td>
                <td class="column-teachers">10</td>
                <td class="column-demand">50%</td>
              </tr>
            </tbody>
          </table>
        </div>
      `
      
      const newController = application.getControllerForElementAndIdentifier(
        document.querySelector('[data-controller="column-visibility"]'),
        "column-visibility"
      )
      
      // Check that states were restored
      expect(document.querySelector('[data-column="name"]').checked).toBe(true)
      expect(document.querySelector('[data-column="district"]').checked).toBe(false)
      expect(document.querySelector('[data-column="type"]').checked).toBe(true)
      expect(document.querySelector('[data-column="federal"]').checked).toBe(true)
    })
  })

  describe("getCheckedCount", () => {
    it("returns correct count of checked checkboxes", () => {
      // Initially 3 columns are checked (name, district, type)
      expect(controller.getCheckedCount()).toBe(3)
      
      // Check one more
      const federalCheckbox = document.querySelector('[data-column="federal"]')
      federalCheckbox.checked = true
      expect(controller.getCheckedCount()).toBe(4)
    })
  })
})
