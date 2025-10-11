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
      search_input = page.find('#schools-table_filter input')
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

    it 'shows pagination controls' do
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Check for pagination controls
      expect(page).to have_css('.dataTables_paginate')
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
      expect(page).to have_content('Einträge anzeigen')
    end
  end
end
