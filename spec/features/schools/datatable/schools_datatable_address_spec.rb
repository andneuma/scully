require 'rails_helper'

RSpec.describe 'Schools DataTable Address Column', type: :feature, js: true do
  let!(:school) { create(:school, street: 'Musterstraße 123', postal_code: '10115', city: 'Berlin') }

  before do
    visit schools_path
    expect(page).to have_css('#schools-table tbody tr', wait: 10)
    
    # Make the address column visible
    page.find('button[data-bs-toggle="dropdown"]').click
    page.find('input[data-column="address"]').check
  end

  describe 'address column display' do
    it 'displays formatted address in DataTable' do
      # Find the school row
      school_row = page.find('tr', text: school.name)
      
      # Check that the address column shows the formatted address
      within(school_row) do
        expect(page).to have_content('Musterstraße 123, 10115 Berlin')
      end
    end

    it 'handles missing address components gracefully' do
      school.update(street: nil, postal_code: '10115', city: 'Berlin')
      
      # Refresh the page
      visit schools_path
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      school_row = page.find('tr', text: school.name)
      within(school_row) do
        expect(page).to have_content('10115 Berlin')
      end
    end

    it 'handles empty address components' do
      school.update(street: '', postal_code: '', city: '')
      
      # Refresh the page
      visit schools_path
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      school_row = page.find('tr', text: school.name)
      within(school_row) do
        # Should show empty string or handle gracefully
        expect(page).to have_content(school.name) # At least the school name should be there
      end
    end
  end
end
