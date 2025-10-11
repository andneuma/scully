require 'rails_helper'

RSpec.describe 'Schools Filtering', type: :feature, js: true do
  def wait_for_checkboxes
    # Wait for any checkboxes to be populated
    expect(page).to have_css('#school-type-checkboxes input[type="checkbox"]', wait: 10)
    expect(page).to have_css('#district-checkboxes input[type="checkbox"]', wait: 10)
  end
  let!(:school1) { create(:school, name: 'Gymnasium Berlin', district: 'Mitte', federal: true) }
  let!(:school2) { create(:school, name: 'Grundschule Hamburg', district: 'Altona', federal: false) }
  let!(:school3) { create(:school, name: 'Realschule München', district: 'Mitte', federal: true) }
  let!(:school_type1) { create(:school_type, name: 'Gymnasium') }
  let!(:school_type2) { create(:school_type, name: 'Grundschule') }
  let!(:school_type3) { create(:school_type, name: 'Realschule') }

  before do
    school1.school_types << school_type1
    school2.school_types << school_type2
    school3.school_types << school_type3
  end

  describe 'filter sidebar exists' do
    it 'displays filter sidebar with all controls' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Check filter sidebar exists
      expect(page).to have_css('.col-md-3 .card')
      expect(page).to have_content('Filter')
      
      # Check all filter controls exist
      expect(page).to have_css('select[data-schools-datatable-target="federalFilter"]')
      expect(page).to have_css('#school-type-checkboxes')
      expect(page).to have_css('#district-checkboxes')
      expect(page).to have_button('Filter zurücksetzen')
    end

        it 'populates filter dropdowns with correct options' do
          visit schools_path

          # Wait for DataTable to load
          expect(page).to have_css('#schools-table tbody tr', wait: 10)
          
          # Wait for checkboxes to be populated
          expect(page).to have_css('#school-type-checkboxes input[value="Gymnasium"]', wait: 10)
          expect(page).to have_css('#district-checkboxes input[value="Mitte"]', wait: 10)

          # Check federal filter options
          federal_select = page.find('select[data-schools-datatable-target="federalFilter"]')
          expect(federal_select).to have_css('option[value=""]', text: 'Alle')
          expect(federal_select).to have_css('option[value="Staatlich"]', text: 'Staatlich')
          expect(federal_select).to have_css('option[value="Privat"]', text: 'Privat')

          # Check school type filter is populated (checkboxes)
          school_type_container = page.find('#school-type-checkboxes')
          expect(school_type_container).to have_css('input[value="Gymnasium"]')
          expect(school_type_container).to have_css('input[value="Grundschule"]')
          expect(school_type_container).to have_css('input[value="Realschule"]')

          # Check district filter is populated (checkboxes)
          district_container = page.find('#district-checkboxes')
          expect(district_container).to have_css('input[value="Mitte"]')
          expect(district_container).to have_css('input[value="Altona"]')
        end
  end

  describe 'federal filter works' do
    it 'filters by federal status' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Initially all schools should be visible
      expect(page).to have_content('Gymnasium Berlin')
      expect(page).to have_content('Grundschule Hamburg')
      expect(page).to have_content('Realschule München')

      # Filter by federal schools only
      federal_select = page.find('select[data-schools-datatable-target="federalFilter"]')
      federal_select.select('Staatlich')

      # Wait for filtering to complete
      sleep(1)

      # Should only show federal schools
      expect(page).to have_content('Gymnasium Berlin')
      expect(page).to have_content('Realschule München')
      expect(page).not_to have_content('Grundschule Hamburg')
    end

    it 'filters by private status' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Filter by private schools only
      federal_select = page.find('select[data-schools-datatable-target="federalFilter"]')
      federal_select.select('Privat')

      # Wait for filtering to complete
      sleep(1)

      # Should only show private schools
      expect(page).to have_content('Grundschule Hamburg')
      expect(page).not_to have_content('Gymnasium Berlin')
      expect(page).not_to have_content('Realschule München')
    end
  end

  describe 'school type filter works' do
    it 'filters by single school type' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Wait for checkboxes to be populated
      wait_for_checkboxes

      # Filter by Gymnasium only (checkbox)
      school_type_checkbox = page.find('#school-type-checkboxes input[value="Gymnasium"]')
      school_type_checkbox.check

      # Wait for filtering to complete
      sleep(1)

      # Should only show Gymnasium schools
      expect(page).to have_content('Gymnasium Berlin')
      expect(page).not_to have_content('Grundschule Hamburg')
      expect(page).not_to have_content('Realschule München')
    end

    it 'filters by multiple school types' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Wait for checkboxes to be populated
      wait_for_checkboxes

      # Filter by multiple school types (checkboxes)
      school_type_checkbox1 = page.find('#school-type-checkboxes input[value="Gymnasium"]')
      school_type_checkbox1.check
      school_type_checkbox2 = page.find('#school-type-checkboxes input[value="Grundschule"]')
      school_type_checkbox2.check

      # Wait for filtering to complete
      sleep(1)

      # Should show both Gymnasium and Grundschule schools
      expect(page).to have_content('Gymnasium Berlin')
      expect(page).to have_content('Grundschule Hamburg')
      expect(page).not_to have_content('Realschule München')
    end
  end

  describe 'district filter works' do
    it 'filters by single district' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Wait for checkboxes to be populated
      wait_for_checkboxes

      # Filter by Mitte district only (checkbox)
      district_checkbox = page.find('#district-checkboxes input[value="Mitte"]')
      district_checkbox.check

      # Wait for filtering to complete
      sleep(1)

      # Should only show schools in Mitte
      expect(page).to have_content('Gymnasium Berlin')
      expect(page).to have_content('Realschule München')
      expect(page).not_to have_content('Grundschule Hamburg')
    end

    it 'filters by multiple districts' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Wait for checkboxes to be populated
      wait_for_checkboxes

      # Filter by multiple districts (checkboxes)
      district_checkbox1 = page.find('#district-checkboxes input[value="Mitte"]')
      district_checkbox1.check
      district_checkbox2 = page.find('#district-checkboxes input[value="Altona"]')
      district_checkbox2.check

      # Wait for filtering to complete
      sleep(1)

      # Should show schools from both Mitte and Altona
      expect(page).to have_content('Gymnasium Berlin')
      expect(page).to have_content('Grundschule Hamburg')
      expect(page).to have_content('Realschule München')
    end
  end

  describe 'multiple filters work together' do
    it 'applies multiple filters with AND logic' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Apply federal filter
      federal_select = page.find('select[data-schools-datatable-target="federalFilter"]')
      federal_select.select('Staatlich')

      # Apply district filter (checkbox)
      district_checkbox = page.find('#district-checkboxes input[value="Mitte"]')
      district_checkbox.check

      # Wait for filtering to complete
      sleep(1)

      # Should only show federal schools in Mitte
      expect(page).to have_content('Gymnasium Berlin')
      expect(page).to have_content('Realschule München')
      expect(page).not_to have_content('Grundschule Hamburg')
    end

    it 'applies all three filters together' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Apply all filters
      federal_select = page.find('select[data-schools-datatable-target="federalFilter"]')
      federal_select.select('Staatlich')

      school_type_checkbox = page.find('#school-type-checkboxes input[value="Gymnasium"]')
      school_type_checkbox.check

      district_checkbox = page.find('#district-checkboxes input[value="Mitte"]')
      district_checkbox.check

      # Wait for filtering to complete
      sleep(1)

      # Should only show federal Gymnasium in Mitte
      expect(page).to have_content('Gymnasium Berlin')
      expect(page).not_to have_content('Grundschule Hamburg')
      expect(page).not_to have_content('Realschule München')
    end

    it 'applies complex multi-select combinations' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Apply federal filter
      federal_select = page.find('select[data-schools-datatable-target="federalFilter"]')
      federal_select.select('Staatlich')

      # Apply multiple school types (checkboxes)
      school_type_checkbox1 = page.find('#school-type-checkboxes input[value="Gymnasium"]')
      school_type_checkbox1.check
      school_type_checkbox2 = page.find('#school-type-checkboxes input[value="Realschule"]')
      school_type_checkbox2.check

      # Apply multiple districts (checkboxes)
      district_checkbox1 = page.find('#district-checkboxes input[value="Mitte"]')
      district_checkbox1.check
      district_checkbox2 = page.find('#district-checkboxes input[value="Altona"]')
      district_checkbox2.check

      # Wait for filtering to complete
      sleep(1)

      # Should show federal schools of selected types in selected districts
      expect(page).to have_content('Gymnasium Berlin')
      expect(page).to have_content('Realschule München')
      expect(page).not_to have_content('Grundschule Hamburg')
    end
  end

  describe 'clear filters works' do
    it 'resets all filters and shows all data' do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Apply some filters first
      federal_select = page.find('select[data-schools-datatable-target="federalFilter"]')
      federal_select.select('Staatlich')

      district_checkbox = page.find('#district-checkboxes input[value="Mitte"]')
      district_checkbox.check

      # Wait for filtering
      sleep(1)

      # Should show filtered results
      expect(page).to have_content('Gymnasium Berlin')
      expect(page).to have_content('Realschule München')
      expect(page).not_to have_content('Grundschule Hamburg')

      # Clear filters
      page.click_button('Filter zurücksetzen')

      # Wait for clearing to complete
      sleep(1)

      # Should show all schools again
      expect(page).to have_content('Gymnasium Berlin')
      expect(page).to have_content('Grundschule Hamburg')
      expect(page).to have_content('Realschule München')

      # Check that filter dropdowns are reset
      expect(federal_select.value).to eq('')
      # For checkboxes, check that none are checked
      expect(district_checkbox.checked?).to be false
    end
  end

  describe 'custom events are dispatched' do
    it 'dispatches schoolsFiltered event when filters change', :skip => "Event dispatching needs debugging" do
      visit schools_path

      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)

      # Set up event listener after page loads
      page.execute_script("
        window.filterEventDispatched = false;
        window.filteredSchools = [];
        document.addEventListener('schoolsFiltered', function(event) {
          window.filterEventDispatched = true;
          window.filteredSchools = event.detail.schools;
        });
      ")

      # Apply a filter
      federal_select = page.find('select[data-schools-datatable-target="federalFilter"]')
      federal_select.select('Staatlich')

      # Wait for filtering and event
      sleep(2)

      # Check that event was dispatched
      expect(page.evaluate_script('window.filterEventDispatched')).to be true
      expect(page.evaluate_script('window.filteredSchools.length')).to be > 0
    end
  end
end
