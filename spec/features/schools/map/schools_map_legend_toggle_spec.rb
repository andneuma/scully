require 'rails_helper'

RSpec.describe 'Schools Map Legend Toggle', type: :feature, js: true do
  let!(:school1) { create(:school, name: 'Gymnasium Berlin', district: 'Mitte', federal: true, latitude: 52.52, longitude: 13.405, students_count: 300) }
  let!(:school2) { create(:school, name: 'Grundschule Hamburg', district: 'Altona', federal: false, latitude: 53.55, longitude: 9.99, students_count: 800) }

  before do
    visit schools_path
    click_button 'Karte' # Click the map tab button
    expect(page).to have_css('#map-container', wait: 10)
    expect(page).to have_css('.leaflet-marker-icon', wait: 10)
  end

  describe 'legend toggle functionality' do
    it 'displays legend with toggle button and title' do
      # Check that legend is present
      expect(page).to have_css('.map-legend')
      expect(page).to have_css('.legend-toggle')
      expect(page).to have_content('Legende')
      
      # Check that legend content is visible initially
      expect(page).to have_css('.legend-content')
      expect(page).to have_content('Schultypen (Form)')
      expect(page).to have_content('Nachfrage (Farbe)')
    end

    it 'toggles legend visibility when button is clicked' do
      # Legend should be visible initially
      expect(page).to have_css('.legend-content')
      
      # Click the toggle button
      find('.legend-toggle').click
      
      # Legend content should be hidden
      expect(page).to have_css('.legend-content', visible: false)
      
      # Click again to show
      find('.legend-toggle').click
      
      # Legend content should be visible again
      expect(page).to have_css('.legend-content', visible: true)
    end

    it 'toggles legend visibility when title is clicked' do
      # Legend should be visible initially
      expect(page).to have_css('.legend-content')
      
      # Click the title
      find('.legend-title').click
      
      # Legend content should be hidden
      expect(page).to have_css('.legend-content', visible: false)
      
      # Click title again to show
      find('.legend-title').click
      
      # Legend content should be visible again
      expect(page).to have_css('.legend-content', visible: true)
    end

    it 'changes toggle button icon when toggled' do
      # Initially should show chevron-up icon (legend visible)
      expect(page).to have_css('.legend-toggle i.fa-chevron-up')
      
      # Click to hide legend
      find('.legend-toggle').click
      
      # Should show chevron-down icon (legend hidden)
      expect(page).to have_css('.legend-toggle i.fa-chevron-down')
      
      # Click to show legend again
      find('.legend-toggle').click
      
      # Should show chevron-up icon again
      expect(page).to have_css('.legend-toggle i.fa-chevron-up')
    end

    it 'maintains legend state when switching between tabs' do
      # Hide legend
      find('.legend-toggle').click
      expect(page).to have_css('.legend-content', visible: false)
      
      # Switch to table tab
      click_button 'Tabelle'
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Switch back to map tab
      click_button 'Karte'
      expect(page).to have_css('#map-container', wait: 10)
      
      # Legend should still be hidden
      expect(page).to have_css('.legend-content', visible: false)
    end
  end

  describe 'legend content sections' do
    it 'displays all legend sections when visible' do
      # All sections should be visible
      expect(page).to have_content('Schultypen (Form)')
      expect(page).to have_content('Nachfrage (Farbe)')
      expect(page).to have_content('Schulgröße (Größe)')
      
      # Check for specific legend items
      expect(page).to have_content('Gymnasium')
      expect(page).to have_content('Gemeinschaftsschule')
      expect(page).to have_content('ISS')
      expect(page).to have_content('Andere')
    end

    it 'hides all legend sections when toggled off' do
      # Hide legend
      find('.legend-toggle').click
      
      # All content should be hidden
      expect(page).to have_css('.legend-content', visible: false)
    end
  end
end
