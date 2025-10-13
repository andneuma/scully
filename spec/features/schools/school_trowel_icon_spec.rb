require 'rails_helper'

RSpec.describe 'School Trowel Icon', type: :feature do
  let!(:school) { create(:school, name: 'Test School', information: 'This is a test school with some information.') }

  describe 'school information section' do
    it 'displays fa-trowel-bricks icon in the card header' do
      visit school_path(school)
      
      # Check that the card header has the trowel-bricks icon
      information_header = page.find('.card-header.bg-pear', text: 'Schulprofil')
      within(information_header) do
        expect(page).to have_css('.fa-solid.fa-trowel-bricks')
      end
    end

    it 'displays the Schulprofil title with the icon' do
      visit school_path(school)
      
      # Check that the card header displays both the icon and title
      # Look for the specific information card header
      information_header = page.find('.card-header.bg-pear', text: 'Schulprofil')
      within(information_header) do
        expect(page).to have_css('.fa-solid.fa-trowel-bricks')
        expect(page).to have_content('Schulprofil')
      end
    end
  end
end
