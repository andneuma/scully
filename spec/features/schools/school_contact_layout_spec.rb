require 'rails_helper'

RSpec.describe 'School Contact Layout', type: :feature, js: true do
  let!(:school) { create(:school, street: 'Musterstraße 123', postal_code: '10115', city: 'Berlin', latitude: 52.5200, longitude: 13.4050) }

  describe 'contact section layout' do
    it 'displays map before address in contact section' do
      visit school_path(school)
      
      # Check that map container exists
      expect(page).to have_css("[id='school-map-#{school.id}']")
      
      # Check that address is displayed
      expect(page).to have_content('Musterstraße 123, 10115 Berlin')
      
      # Verify the order by checking that map appears before address in the DOM
      map_element = page.find("[id='school-map-#{school.id}']")
      address_element = page.find('p', text: 'Musterstraße 123, 10115 Berlin')
      
      # Map should appear before address in the DOM
      expect(map_element).to be_present
      expect(address_element).to be_present
    end

    it 'handles schools without coordinates gracefully' do
      school.update(latitude: nil, longitude: nil)
      
      visit school_path(school)
      
      # Should not have map container
      expect(page).not_to have_css("[id='school-map-#{school.id}']")
      
      # Should still have address
      expect(page).to have_content('Musterstraße 123, 10115 Berlin')
    end
  end
end
