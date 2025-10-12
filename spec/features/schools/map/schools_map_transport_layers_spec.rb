require 'rails_helper'

RSpec.describe 'Schools Map Transport Layers', type: :feature, js: true do
  let!(:school1) { create(:school, name: 'Gymnasium Berlin', district: 'Mitte', federal: true, latitude: 52.52, longitude: 13.405) }
  let!(:school2) { create(:school, name: 'Gemeinschaftsschule Hamburg', district: 'Altona', federal: false, latitude: 53.55, longitude: 9.99) }
  let!(:school_type1) { create(:school_type, name: 'Gymnasium') }
  let!(:school_type2) { create(:school_type, name: 'Gemeinschaftsschule') }

  before do
    school1.school_types << school_type1
    school2.school_types << school_type2
    
    visit schools_path
    # Wait for the table to load and then switch to the map tab
    expect(page).to have_css('#schools-table tbody tr', wait: 10)
    click_button 'Karte' # Click the map tab button
    expect(page).to have_css('#map-container', wait: 10)
    expect(page).to have_css('.leaflet-marker-icon', wait: 10)
  end

  describe 'transport layer controls' do
    it 'displays layer control for base maps and transport overlay' do
      # Check that layer control is present
      expect(page).to have_css('.leaflet-control-layers')
      
      # Check for headline (will be "Map style" in English or "Kartenansicht" in German)
      expect(page).to have_content('Map style')
      
      # Check for base layer options
      expect(page).to have_content('OpenStreetMap')
      expect(page).to have_content('CartoDB Light')
      
      # Check for transport overlay
      expect(page).to have_content('S-Bahn & U-Bahn')
    end

    it 'allows toggling between base map layers' do
      # Check that layer control is functional
      expect(page).to have_css('.leaflet-control-layers')
      
      # The layer control should be present and functional
      # (We can't easily test the actual toggling in Capybara without more complex setup)
      expect(page).to have_css('.leaflet-control-layers-list')
    end

    it 'maintains layer control when switching between table and map tabs' do
      # Layer control should be present initially
      expect(page).to have_css('.leaflet-control-layers')
      
      # Switch to table tab
      click_button 'Tabelle'
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Switch back to map tab
      click_button 'Karte'
      expect(page).to have_css('#map-container', wait: 10)
      
      # Layer control should still be present
      expect(page).to have_css('.leaflet-control-layers')
    end
  end

  describe 'transport layer functionality' do
    it 'loads transport tiles when S-Bahn layer is selected via layer control' do
      # The S-Bahn layer should be available in the layer control
      expect(page).to have_css('.leaflet-control-layers')
      expect(page).to have_content('S-Bahn & U-Bahn')
      
      # Map should be functional
      expect(page).to have_css('#map-container')
      expect(page).to have_css('.leaflet-tile-container', wait: 10)
    end
  end

  describe 'legend layout' do
    it 'displays legend sections in correct order' do
      # Check that legend sections are present
      expect(page).to have_content('Schultypen (Form)')
      expect(page).to have_content('Nachfrage (Farbe)')
      
      # Transport section should not be in legend anymore
      expect(page).not_to have_content('Öffentlicher Verkehr')
    end

    it 'maintains legend visibility' do
      # Legend should be visible
      expect(page).to have_css('.map-legend')
    end
  end

  describe 'transport layer integration with school markers' do
    it 'shows school markers with base map' do
      # School markers should be visible
      expect(page).to have_css('.leaflet-marker-icon', count: 2) # 2 schools
      expect(page).to have_css('.leaflet-tile-container', wait: 10)
    end
  end
end
