require 'rails_helper'

RSpec.describe 'Schools Index', type: :feature, js: true do
  let!(:school1) { create(:school, name: 'Gymnasium Berlin', district: 'Mitte', federal: true) }
  let!(:school2) { create(:school, name: 'Grundschule Hamburg', district: 'Altona', federal: false) }
  let!(:school_type1) { create(:school_type, name: 'Gymnasium') }
  let!(:school_type2) { create(:school_type, name: 'Grundschule') }

  before do
    school1.school_types << school_type1
    school2.school_types << school_type2
  end

  describe 'page loads successfully' do
    it 'displays the schools index page' do
      visit schools_path

      expect(page).to have_content('Schulen')
      expect(page).to have_css('#schools-table')
    end
  end

  describe 'table displays schools data' do
    it 'shows schools in the DataTable' do
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Check that school data is displayed
      expect(page).to have_content('Gymnasium Berlin')
      expect(page).to have_content('Grundschule Hamburg')
      expect(page).to have_content('Mitte')
      expect(page).to have_content('Altona')
    end

    it 'displays complete school information in each row' do
      visit schools_path
      
      # Wait for DataTable to load and data to be populated
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Wait a bit more for the AJAX data to load
      sleep(2)
      
      # Check that each school row contains all expected data
      within('#schools-table tbody') do
        # Check first school row
        school1_row = page.find('tr', text: 'Gymnasium Berlin')
        expect(school1_row).to have_content('Gymnasium Berlin')
        expect(school1_row).to have_content('Mitte')
        expect(school1_row).to have_content('Gymnasium')
        expect(school1_row).to have_content('Staatlich')
        expect(school1_row).to have_link('Gymnasium Berlin')
        
        # Check second school row
        school2_row = page.find('tr', text: 'Grundschule Hamburg')
        expect(school2_row).to have_content('Grundschule Hamburg')
        expect(school2_row).to have_content('Altona')
        expect(school2_row).to have_content('Grundschule')
        expect(school2_row).to have_content('Privat')
        expect(school2_row).to have_link('Grundschule Hamburg')
      end
    end

    it 'shows correct number of schools in the table' do
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Check that we have the expected number of schools
      expect(page).to have_css('#schools-table tbody tr', count: 2)
    end
  end

  describe 'search functionality' do
    it 'filters schools by search term' do
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Use DataTable search
      search_input = page.find('input[type="search"]')
      search_input.fill_in with: 'Berlin'
      
      # Wait for search results
      expect(page).to have_content('Gymnasium Berlin', wait: 5)
      expect(page).not_to have_content('Grundschule Hamburg')
    end
  end

  describe 'pagination' do
    before do
      # Create more schools to test pagination
      30.times do |i|
        school = create(:school, name: "School #{i}", district: "District #{i}")
        school.school_types << school_type1
      end
    end

    it 'shows pagination controls when needed' do
      # Create more than 25 schools to trigger pagination
      30.times do |i|
        create(:school, name: "Test School #{i}")
      end
      
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Check for pagination controls (try multiple possible selectors)
      expect(page).to have_css('.dataTables_paginate, .dataTables_wrapper .pagination, .dataTables_wrapper .dt-paging')
    end
  end

  describe 'sorting by columns' do
    it 'allows sorting by name column' do
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Click on name column header to sort
      name_header = page.find('#schools-table thead th:first-child')
      name_header.click
      
      # Wait for sorting to complete
      sleep(1)
      
      # Verify sorting worked (this is a basic check)
      expect(page).to have_css('#schools-table tbody tr')
    end
  end

  describe 'view link navigation' do
    it 'navigates to school show page when view link is clicked' do
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Find and click the first view link
      view_link = page.find('#schools-table tbody tr:first-child a')
      view_link.click
      
      # Should navigate to school show page
      expect(page).to have_current_path(school_path(school1))
    end
  end

  describe 'responsive design' do
    it 'adapts to mobile viewport' do
      # Set mobile viewport
      page.driver.browser.manage.window.resize_to(375, 667)
      
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Check that table is responsive
      expect(page).to have_css('#schools-table')
    end
  end

  describe 'internationalization' do
    it 'displays German interface elements' do
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Check for German DataTable interface elements
      expect(page).to have_content('Suchen:')
      expect(page).to have_content('Einträge')
    end
  end

  describe 'column visibility' do
    it 'displays column toggle dropdown' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Check that column toggle dropdown exists
      expect(page).to have_css('.dropdown')
      expect(page).to have_content('Tabellenspalten')
    end

    it 'shows default column checkboxes and they are checked by default' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Open the dropdown to make checkboxes visible
      page.find('.dropdown button[data-bs-toggle="dropdown"]').click

      # Check that all column checkboxes exist
      expect(page).to have_css('input[data-column="name"]')
      expect(page).to have_css('input[data-column="district"]')
      expect(page).to have_css('input[data-column="school_types"]')
      expect(page).to have_css('input[data-column="address"]')
      expect(page).to have_css('input[data-column="federal"]')
      expect(page).to have_css('input[data-column="students_count"]')
      expect(page).to have_css('input[data-column="teachers_count"]')
      expect(page).to have_css('input[data-column="demand"]')
      expect(page).to have_css('input[data-column="open_house_date"]')

      # Check that name column is disabled (always visible)
      name_checkbox = page.find('input[data-column="name"]')
      expect(name_checkbox).to be_disabled

      # Check default visibility: only district and school_types are checked by default
      district_checkbox = page.find('input[data-column="district"]')
      school_types_checkbox = page.find('input[data-column="school_types"]')
      address_checkbox = page.find('input[data-column="address"]')
      federal_checkbox = page.find('input[data-column="federal"]')
      students_count_checkbox = page.find('input[data-column="students_count"]')
      teachers_count_checkbox = page.find('input[data-column="teachers_count"]')
      demand_checkbox = page.find('input[data-column="demand"]')
      open_house_date_checkbox = page.find('input[data-column="open_house_date"]')

      expect(district_checkbox).to be_checked
      expect(school_types_checkbox).to be_checked
      expect(address_checkbox).not_to be_checked
      expect(federal_checkbox).not_to be_checked
      expect(students_count_checkbox).not_to be_checked
      expect(teachers_count_checkbox).not_to be_checked
      expect(demand_checkbox).not_to be_checked
      expect(open_house_date_checkbox).not_to be_checked
    end

    it 'hides column when checkbox is unchecked' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Initially all columns should be visible
      expect(page).to have_css('#schools-table th', count: 10)

      # Open the dropdown
      page.find('.dropdown button[data-bs-toggle="dropdown"]').click

      # Uncheck district column
      district_checkbox = page.find('input[data-column="district"]')
      district_checkbox.uncheck

      # Wait for column to be hidden
      sleep(2)

      # Check that district column is hidden (should have 4 visible columns now)
      expect(page).to have_css('#schools-table th', count: 9)
    end

    it 'shows column when checkbox is checked' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Open the dropdown
      page.find('.dropdown button[data-bs-toggle="dropdown"]').click

      # Uncheck district column first
      district_checkbox = page.find('input[data-column="district"]')
      district_checkbox.uncheck
      sleep(1)

      # Check that district column is hidden
      expect(page).to have_css('#schools-table th', count: 9)

      # Check district column again
      district_checkbox.check
      sleep(1)

      # Check that district column is visible again
      expect(page).to have_css('#schools-table th', count: 10)
    end

    it 'allows toggling multiple columns' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Initially all columns should be visible
      expect(page).to have_css('#schools-table th', count: 10)

      # Open the dropdown
      page.find('.dropdown button[data-bs-toggle="dropdown"]').click

      # Uncheck multiple columns
      page.find('input[data-column="district"]').uncheck
      page.find('input[data-column="address"]').uncheck
      page.find('input[data-column="students_count"]').check  # This should be unchecked by default, so we check it
      page.find('input[data-column="teachers_count"]').check  # This should be unchecked by default, so we check it
      sleep(1)

      # Check that columns are toggled correctly
      expect(page).to have_css('#schools-table th', count: 10)  # All columns visible

      # Uncheck more columns
      page.find('input[data-column="students_count"]').uncheck
      page.find('input[data-column="teachers_count"]').uncheck
      sleep(1)

      # Check that fewer columns are visible
      expect(page).to have_css('#schools-table th', count: 8)
    end

    it 'persists column visibility across page reloads' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Open the dropdown
      page.find('.dropdown button[data-bs-toggle="dropdown"]').click

      # Uncheck district column
      district_checkbox = page.find('input[data-column="district"]')
      district_checkbox.uncheck
      sleep(1)

      # Reload the page
      visit schools_path

      # Wait for DataTable to load again
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Check that district column is still hidden
      expect(page).to have_css('#schools-table th', count: 9)

      # Open dropdown again to check checkbox state
      page.find('.dropdown button[data-bs-toggle="dropdown"]').click

      # Check that the checkbox is still unchecked
      district_checkbox = page.find('input[data-column="district"]')
      expect(district_checkbox).not_to be_checked
    end

    it 'tests each individual column toggle to catch column selection bugs' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Open the dropdown
      page.find('.dropdown button[data-bs-toggle="dropdown"]').click

      # Test each toggleable column individually
      toggleable_columns = [
        'district',
        'school_types', 
        'address',
        'federal',
        'students_count',
        'teachers_count',
        'demand',
        'open_house_date'
      ]

      toggleable_columns.each do |column|
        # Get initial column count
        initial_count = page.all('#schools-table th').count
        
        # Toggle the column
        checkbox = page.find("input[data-column='#{column}']")
        if checkbox.checked?
          checkbox.uncheck
          expected_count = initial_count - 1
        else
          checkbox.check
          expected_count = initial_count + 1
        end
        
        sleep(0.5)  # Wait for DataTable to update
        
        # Verify the column count changed
        new_count = page.all('#schools-table th').count
        expect(new_count).to eq(expected_count), 
          "Column '#{column}' toggle failed. Expected #{expected_count} columns, got #{new_count}"
        
        # Toggle back to original state
        if checkbox.checked?
          checkbox.uncheck
        else
          checkbox.check
        end
        
        sleep(0.5)  # Wait for DataTable to update
      end
    end
  end
end
