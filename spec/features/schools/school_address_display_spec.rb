require 'rails_helper'

RSpec.describe 'School Address Display', type: :feature do
  let!(:school) { create(:school, street: 'Musterstraße 123', postal_code: '10115', city: 'Berlin') }

  describe 'school show page' do
    it 'displays formatted address in contact section' do
      visit school_path(school)
      
      expect(page).to have_content('Musterstraße 123, 10115 Berlin')
    end
  end

  describe 'home page' do
    it 'displays formatted address in school cards' do
      visit root_path
      
      expect(page).to have_content('Musterstraße 123, 10115 Berlin')
    end
  end
end
