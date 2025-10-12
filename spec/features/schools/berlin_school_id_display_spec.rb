require 'rails_helper'

RSpec.describe 'Berlin School ID Display in DataTable', type: :feature, js: true do
  let!(:school_with_id) { create(:school, name: 'Test School', berlin_school_id: '06K11') }
  let!(:school_without_id) { create(:school, name: 'Another School', berlin_school_id: nil) }

  before do
    visit schools_path
    expect(page).to have_css('#schools-table tbody tr', wait: 10)
  end

  describe 'berlin_school_id display in name column' do
    it 'displays school name with berlin_school_id when present' do
      # Check that the school with berlin_school_id shows the ID in parentheses
      expect(page).to have_content('Test School (06K11)')
    end

    it 'displays school name without berlin_school_id when not present' do
      # Check that the school without berlin_school_id shows just the name
      expect(page).to have_content('Another School')
      expect(page).not_to have_content('Another School (')
    end


    it 'renders the berlin_school_id in the DataTable name column' do
      # Check that the DataTable renders the name with berlin_school_id
      within('#schools-table tbody') do
        expect(page).to have_link('Test School (06K11)', href: "/schools/#{school_with_id.id}")
        expect(page).to have_link('Another School', href: "/schools/#{school_without_id.id}")
      end
    end
  end
end
