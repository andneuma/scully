require 'rails_helper'

RSpec.describe 'Berlin School ID Display in DataTable', type: :feature, js: true do
  describe 'berlin_school_id display in child rows' do
    it 'displays berlin_school_id in child row when present' do
      school = create(:school, name: 'Test School', berlin_school_id: '06K11', federal: true, latitude: 52.5200, longitude: 13.4050)
      school_type = create(:school_type, name: 'Gymnasium')
      school.school_types << school_type

      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Click expand icon
      first_expand_icon = page.first('.expand-icon')
      first_expand_icon.click

      # Check that school ID appears in child row General Data section
      within('.child-row .col-md-4:first-child') do
        expect(page).to have_content('School Number: 06K11')
      end
    end

    it 'does not display School Number field when berlin_school_id is blank' do
      school = create(:school, name: 'Another School', berlin_school_id: nil, federal: false, latitude: 52.5200, longitude: 13.4050)
      school_type = create(:school_type, name: 'Integrierte Sekundarschule (ISS)')
      school.school_types << school_type

      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Click expand icon
      first_expand_icon = page.first('.expand-icon')
      first_expand_icon.click

      # Check that School Number field is not displayed
      within('.child-row .col-md-4:first-child') do
        expect(page).not_to have_content('School Number:')
      end
    end
  end
end
