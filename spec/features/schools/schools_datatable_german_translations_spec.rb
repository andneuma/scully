require 'rails_helper'

RSpec.describe 'Schools DataTable German Translations', type: :feature, js: true do
  describe 'DataTable displays German translations' do
    it 'shows German text for DataTable controls' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Check for German translations
      expect(page).to have_content('Suchen:')
      expect(page).to have_content('Einträge anzeigen')
      expect(page).to have_content('Einträge')
      
      # Check that English translations are NOT present
      expect(page).not_to have_content('Search:')
      expect(page).not_to have_content('Show entries')
    end

    it 'shows search input with proper styling' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Check that search input exists
      expect(page).to have_css('input[type="search"]')
    end
  end
end
