require 'rails_helper'

RSpec.describe 'Schools Tabbed Interface', type: :feature, js: true do
  let!(:school1) { create(:school, name: 'Gymnasium Berlin', district: 'Mitte', federal: true) }
  let!(:school2) { create(:school, name: 'Grundschule Hamburg', district: 'Altona', federal: false) }
  let!(:school_type1) { create(:school_type, name: 'Gymnasium') }
  let!(:school_type2) { create(:school_type, name: 'Grundschule') }

  before do
    school1.school_types << school_type1
    school2.school_types << school_type2
  end

  describe 'tab navigation exists' do
    it 'displays both table and map tabs' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Check that both tabs exist
      expect(page).to have_css('#table-tab')
      expect(page).to have_css('#map-tab')
      
      # Check tab labels
      expect(page).to have_content('Tabelle')
      expect(page).to have_content('Karte')
    end

    it 'shows table tab as active by default' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Check that table tab is active (Bootstrap uses aria-selected)
      table_tab = page.find('#table-tab')
      expect(table_tab['aria-selected']).to eq('true')
      
      # Check that table pane is visible
      expect(page).to have_css('#table-pane.show.active')
    end

    it 'shows map tab as inactive by default' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Check that map tab is not active
      map_tab = page.find('#map-tab')
      expect(map_tab['aria-selected']).to eq('false')
      
      # Check that map pane is not visible
      expect(page).not_to have_css('#map-pane.show.active')
    end
  end

  describe 'tab switching works' do
    it 'switches to map tab when clicked' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Click on map tab
      page.find('#map-tab').click

      # Check that map tab is now active
      map_tab = page.find('#map-tab')
      expect(map_tab['aria-selected']).to eq('true')
      
      # Check that map pane is visible
      expect(page).to have_css('#map-pane.show.active')
      
      # Check that table pane is not visible
      expect(page).not_to have_css('#table-pane.show.active')
    end

    it 'switches back to table tab when clicked' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Switch to map tab first
      page.find('#map-tab').click
      expect(page).to have_css('#map-pane.show.active')

      # Switch back to table tab
      page.find('#table-tab').click

      # Check that table tab is active again
      table_tab = page.find('#table-tab')
      expect(table_tab['aria-selected']).to eq('true')
      
      # Check that table pane is visible
      expect(page).to have_css('#table-pane.show.active')
      
      # Check that map pane is not visible
      expect(page).not_to have_css('#map-pane.show.active')
    end
  end

  describe 'map tab content' do
    it 'displays map placeholder content' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Switch to map tab
      page.find('#map-tab').click

      # Check map tab content
      expect(page).to have_content('Karte')
      expect(page).to have_content('Karte wird in Kürze verfügbar sein')
      expect(page).to have_content('Karte wird hier angezeigt')
      
      # Check map container exists
      expect(page).to have_css('#map-container')
    end
  end

  describe 'filters work across tabs' do
    it 'applies filters and maintains them when switching tabs' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Apply a filter
      federal_select = page.find('select[data-schools-datatable-target="federalFilter"]')
      federal_select.select('Staatlich')

      # Wait for filtering
      sleep(1)

      # Check that only federal schools are shown
      expect(page).to have_content('Gymnasium Berlin')
      expect(page).not_to have_content('Grundschule Hamburg')

      # Switch to map tab
      page.find('#map-tab').click

      # Switch back to table tab
      page.find('#table-tab').click

      # Check that filter is still applied
      expect(page).to have_content('Gymnasium Berlin')
      expect(page).not_to have_content('Grundschule Hamburg')
    end
  end

  describe 'DataTable functionality in tabs' do
    it 'maintains DataTable functionality when switching tabs' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Switch to map tab and back
      page.find('#map-tab').click
      page.find('#table-tab').click

      # Check that DataTable is still functional
      expect(page).to have_css('#schools-table tbody tr')
      
      # Check that search still works (DataTables search is in the table wrapper)
      # Try different possible selectors for DataTables search
      search_input = page.find('input[type="search"]')
      search_input.fill_in with: 'Berlin'
      
      # Wait for search results
      expect(page).to have_content('Gymnasium Berlin', wait: 5)
      expect(page).not_to have_content('Grundschule Hamburg')
    end
  end

  describe 'accessibility' do
    it 'has proper ARIA attributes for tabs' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Check tab navigation has proper role
      expect(page).to have_css('ul[role="tablist"]')
      
      # Check tab buttons have proper roles
      table_tab = page.find('#table-tab')
      expect(table_tab['role']).to eq('tab')
      expect(table_tab['aria-selected']).to eq('true')
      
      map_tab = page.find('#map-tab')
      expect(map_tab['role']).to eq('tab')
      expect(map_tab['aria-selected']).to eq('false')
      
      # Check tab panels have proper roles
      expect(page).to have_css('#table-pane[role="tabpanel"]')
      # Map pane might not be visible, so check it exists but don't require visibility
      expect(page).to have_css('#map-pane[role="tabpanel"]', visible: false)
    end
  end
end
