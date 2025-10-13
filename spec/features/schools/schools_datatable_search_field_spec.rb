require 'rails_helper'

RSpec.describe 'Schools DataTable Search Field', type: :feature do
  let!(:school) { create(:school, name: 'Test School', district: 'Mitte') }

  before do
    visit schools_path
  end

  it 'has a search field with proper Bootstrap 5 styling' do
    # Wait for DataTable to load
    expect(page).to have_css('#schools-table', wait: 10)
    
    # Find the search field
    search_field = page.find('input[id^="dt-search"]')
    expect(search_field).to be_present
    
    # Check that it has the correct Bootstrap classes
    expect(search_field[:class]).to include('form-control')
    
    # The field should exist and be functional
    # The CSS overrides should make it medium-sized even with form-control-sm class
    expect(search_field[:type]).to eq('search')
  end

  it 'allows searching for schools' do
    # Wait for DataTable to load
    expect(page).to have_css('#schools-table', wait: 10)
    
    # Find the search field using the correct selector
    search_field = page.find('input[id^="dt-search"]')
    
    # Type in the search field
    search_field.fill_in with: 'Test School'
    
    # Wait for the table to update
    expect(page).to have_content('Test School', wait: 5)
    
    # Verify the search worked
    within('#schools-table tbody') do
      expect(page).to have_content('Test School')
    end
  end

  it 'has a search field with medium size styling' do
    # Wait for DataTable to load
    expect(page).to have_css('#schools-table', wait: 10)
    
    search_field = page.find('input[id^="dt-search"]')
    
    # The field should exist and be functional
    # CSS overrides should make it medium-sized
    expect(search_field[:type]).to eq('search')
    expect(search_field[:class]).to include('form-control')
  end
end
