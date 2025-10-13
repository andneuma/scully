require 'rails_helper'

RSpec.describe 'Schools DataTable Child Rows Search', type: :feature, js: true do
  let!(:school1) { create(:school, 
    name: 'Test Gymnasium', 
    district: 'Mitte', 
    federal: true,
    berlin_school_id: '01Y01',
    students_count: 500,
    teachers_count: 45,
    latitude: 52.5200,
    longitude: 13.4050
  ) }
  let!(:school2) { create(:school, 
    name: 'Test Grundschule', 
    district: 'Charlottenburg', 
    federal: false,
    berlin_school_id: '02K01',
    students_count: 200,
    teachers_count: 20,
    latitude: 52.5200,
    longitude: 13.4050
  ) }
  let!(:school_type1) { create(:school_type, name: 'Gymnasium') }
  let!(:school_type2) { create(:school_type, name: 'Grundschule') }

  before do
    school1.school_types << school_type1
    school2.school_types << school_type2
  end

  describe 'child row content is searchable' do
    it 'finds schools by Berlin school ID' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Search for Berlin school ID
      search_input = page.find('input[type="search"]')
      search_input.fill_in with: '01Y01'

      # Wait for search to complete
      sleep(1)

      # Should only show the school with that ID
      expect(page).to have_content('Test Gymnasium')
      expect(page).not_to have_content('Test Grundschule')
    end

    it 'finds schools by degrees offered' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Search for Abitur (offered by Gymnasium)
      search_input = page.find('input[type="search"]')
      search_input.fill_in with: 'Abitur'

      # Wait for search to complete
      sleep(1)

      # Should only show the school that offers Abitur
      expect(page).to have_content('Test Gymnasium')
      expect(page).not_to have_content('Test Grundschule')
    end

    it 'finds schools by student count' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Search for student count
      search_input = page.find('input[type="search"]')
      search_input.fill_in with: '500'

      # Wait for search to complete
      sleep(1)

      # Should only show the school with 500 students
      expect(page).to have_content('Test Gymnasium')
      expect(page).not_to have_content('Test Grundschule')
    end

    it 'finds schools by federal status' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Search for federal status
      search_input = page.find('input[type="search"]')
      search_input.fill_in with: 'Staatlich'

      # Wait for search to complete
      sleep(1)

      # Should only show the federal school
      expect(page).to have_content('Test Gymnasium')
      expect(page).not_to have_content('Test Grundschule')
    end

    it 'clears search and shows all schools' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Search for something specific
      search_input = page.find('input[type="search"]')
      search_input.fill_in with: '01Y01'

      # Wait for search to complete
      sleep(1)

      # Should only show one school
      expect(page).to have_content('Test Gymnasium')
      expect(page).not_to have_content('Test Grundschule')

      # Clear search
      search_input.fill_in with: ''

      # Wait for search to complete
      sleep(1)

      # Should show all schools again
      expect(page).to have_content('Test Gymnasium')
      expect(page).to have_content('Test Grundschule')
    end
  end
end
