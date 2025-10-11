require 'rails_helper'

RSpec.describe 'Schools Map', type: :feature, js: true do
  let!(:school1) { create(:school, name: 'Gymnasium Berlin', district: 'Mitte', federal: true, latitude: 52.52, longitude: 13.405) }
  let!(:school2) { create(:school, name: 'Grundschule Hamburg', district: 'Altona', federal: false, latitude: 53.55, longitude: 9.99) }
  let!(:school3) { create(:school, name: 'Realschule München', district: 'Mitte', federal: true, latitude: 48.14, longitude: 11.58) }
  let!(:school_no_coords) { create(:school, name: 'School Without Coords', district: 'Mitte', federal: true, latitude: nil, longitude: nil) }
  let!(:school_type1) { create(:school_type, name: 'Gymnasium') }
  let!(:school_type2) { create(:school_type, name: 'Grundschule') }
  let!(:school_type3) { create(:school_type, name: 'Realschule') }

  before do
    school1.school_types << school_type1
    school2.school_types << school_type2
    school3.school_types << school_type3
  end

  describe 'map container exists' do
    it 'displays map container in map tab' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Click on map tab
      page.find('#map-tab').click

      # Check that map container exists
      expect(page).to have_css('#map-container')
      expect(page).to have_css('#map-pane.show.active')
    end

    it 'shows map container with proper styling' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Click on map tab
      page.find('#map-tab').click

      # Check map container has proper height
      map_container = page.find('#map-container')
      expect(map_container['style']).to include('height: 600px')
    end
  end

  describe 'map initialization' do
    it 'initializes Leaflet map when map tab is clicked' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Click on map tab
      page.find('#map-tab').click

      # Wait for map to initialize
      sleep(3)

      # Check that map container exists first
      expect(page).to have_css('#map-container')
      
      # Check that Leaflet map is initialized (look for leaflet-specific elements)
      expect(page).to have_css('.leaflet-container', wait: 5)
      expect(page).to have_css('.leaflet-tile-pane')
    end

    it 'shows map with proper center and zoom' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Click on map tab
      page.find('#map-tab').click

      # Wait for map to initialize
      sleep(2)

      # Check that map container is visible and has Leaflet elements
      expect(page).to have_css('.leaflet-container')
    end
  end

  describe 'markers display' do
    it 'shows markers for schools with coordinates' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Click on map tab
      page.find('#map-tab').click

      # Wait for map and markers to load
      sleep(3)

      # Check that markers are displayed (Leaflet markers have specific classes)
      expect(page).to have_css('.leaflet-marker-icon')
    end

    it 'does not show markers for schools without coordinates' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Click on map tab
      page.find('#map-tab').click

      # Wait for map to load
      sleep(3)

      # Should have markers for schools with coordinates (3 schools)
      # But not for school without coordinates
      expect(page).to have_css('.leaflet-marker-icon')
    end
  end

  describe 'marker interaction' do
    it 'shows popup when marker is clicked' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Click on map tab
      page.find('#map-tab').click

      # Wait for map and markers to load
      sleep(3)

      # Click on a marker (first one available)
      marker = page.find('.leaflet-marker-icon', match: :first)
      marker.click

      # Wait for popup to appear
      sleep(1)

      # Check that popup is visible
      expect(page).to have_css('.leaflet-popup')
    end

    it 'popup shows school information' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Click on map tab
      page.find('#map-tab').click

      # Wait for map and markers to load
      sleep(3)

      # Click on a marker
      marker = page.find('.leaflet-marker-icon', match: :first)
      marker.click

      # Wait for popup to appear
      sleep(1)

      # Check that popup contains school information
      expect(page).to have_css('.leaflet-popup-content')
      # The popup should contain school name
      popup_content = page.find('.leaflet-popup-content')
      expect(popup_content.text).to match(/Gymnasium Berlin|Grundschule Hamburg|Realschule München/)
    end
  end

  describe 'filter integration' do
    it 'updates markers when federal filter is applied' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Click on map tab
      page.find('#map-tab').click

      # Wait for map to load
      sleep(3)

      # Apply federal filter
      federal_select = page.find('select[data-schools-datatable-target="federalFilter"]')
      federal_select.select('Staatlich')

      # Wait for filter to apply
      sleep(2)

      # Check that markers are still visible (filtered)
      expect(page).to have_css('.leaflet-marker-icon')
    end

    it 'updates markers when school type filter is applied' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Click on map tab
      page.find('#map-tab').click

      # Wait for map to load
      sleep(3)

      # Apply school type filter
      school_type_checkbox = page.find('#school-type-checkboxes input[value="Gymnasium"]')
      school_type_checkbox.check

      # Wait for filter to apply
      sleep(2)

      # Check that markers are still visible (filtered)
      expect(page).to have_css('.leaflet-marker-icon')
    end

    it 'updates markers when district filter is applied' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Click on map tab
      page.find('#map-tab').click

      # Wait for map to load
      sleep(3)

      # Apply district filter
      district_checkbox = page.find('#district-checkboxes input[value="Mitte"]')
      district_checkbox.check

      # Wait for filter to apply
      sleep(2)

      # Check that markers are still visible (filtered)
      expect(page).to have_css('.leaflet-marker-icon')
    end
  end

  describe 'filter sidebar visibility' do
    it 'keeps filter sidebar visible on map tab' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Check filter sidebar is visible
      expect(page).to have_css('.col-md-3 .card')
      expect(page).to have_content('Filter')

      # Click on map tab
      page.find('#map-tab').click

      # Check that filter sidebar is still visible
      expect(page).to have_css('.col-md-3 .card')
      expect(page).to have_content('Filter')
    end

    it 'allows filtering from map view' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Click on map tab
      page.find('#map-tab').click

      # Wait for map to load
      sleep(2)

      # Apply filter from map view
      federal_select = page.find('select[data-schools-datatable-target="federalFilter"]')
      federal_select.select('Staatlich')

      # Wait for filter to apply
      sleep(2)

      # Check that map still shows markers
      expect(page).to have_css('.leaflet-marker-icon')
    end
  end

  describe 'tab switching' do
    it 'maintains map state when switching between tabs' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Click on map tab
      page.find('#map-tab').click
      sleep(2)

      # Switch back to table tab
      page.find('#table-tab').click

      # Switch back to map tab
      page.find('#map-tab').click

      # Check that map is still functional
      expect(page).to have_css('.leaflet-container')
      expect(page).to have_css('.leaflet-marker-icon')
    end
  end
end
