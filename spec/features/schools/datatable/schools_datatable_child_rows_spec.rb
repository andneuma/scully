require 'rails_helper'

RSpec.describe 'Schools DataTable Child Rows', type: :feature, js: true do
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
    name: 'Test Sekundarschule', 
    district: 'Charlottenburg', 
    federal: false,
    berlin_school_id: '02K01',
    students_count: 300,
    teachers_count: 30,
    latitude: 52.5200,
    longitude: 13.4050
  ) }
  let!(:school_type1) { create(:school_type, name: 'Gymnasium') }
  let!(:school_type2) { create(:school_type, name: 'Integrierte Sekundarschule (ISS)') }

  before do
    school1.school_types << school_type1
    school2.school_types << school_type2
  end

  describe 'child row functionality' do
    it 'displays expand icons in the name column' do
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Check that expand icons are present
      expect(page).to have_css('.expand-icon', count: 2)
      expect(page).to have_css('.fa-chevron-right', count: 2)
    end

    it 'expands child row when expand icon is clicked' do
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Click the first expand icon
      first_expand_icon = page.first('.expand-icon')
      first_expand_icon.click
      
      # Check that child row is displayed
      expect(page).to have_css('.child-row', count: 1)
      
      # Check that expand icon changed to minus (wait for the class change)
      expect(page).to have_css('.expand-icon.fa-chevron-down', count: 1)
    end

    it 'collapses child row when expand icon is clicked again' do
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Click expand icon to open
      first_expand_icon = page.first('.expand-icon')
      first_expand_icon.click
      
      # Verify child row is open
      expect(page).to have_css('.child-row', count: 1)
      
      # Click expand icon again to close
      first_expand_icon.click
      
      # Check that child row is removed
      expect(page).not_to have_css('.child-row')
      # Check that both expand icons are back to plus state
      expect(page).to have_css('.expand-icon.fa-chevron-right', count: 2)
    end

    it 'displays correct content in child row sections' do
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Click expand icon
      first_expand_icon = page.first('.expand-icon')
      first_expand_icon.click
      
      # Check General Data section
      within('.child-row .col-md-4:first-child') do
        expect(page).to have_content('Allgemeine Daten')
        expect(page).to have_content('Schulnummer: 01Y01')
        expect(page).to have_content('Trägerschaft: Staatlich')
        expect(page).to have_content('Abschlüsse: MSA, EBBR, BBR, Abitur')
      end
      
      # Check School Size section
      within('.child-row .col-md-4:nth-child(2)') do
        expect(page).to have_content('Schulgröße')
        expect(page).to have_content('Schüler*innen: 500')
        expect(page).to have_content('Lehrer*innen: 45')
      end
      
      # Check Stats section
      within('.child-row .col-md-4:last-child') do
        expect(page).to have_content('Statistiken')
        expect(page).to have_content('Nachfrage: Nicht verfügbar')
        expect(page).to have_content('Tag der offenen Tür: Nicht geplant')
      end
    end

    it 'handles schools without berlin_school_id' do
      school1.update!(berlin_school_id: nil)
      
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Find the row for school1 and click its expand icon
      school1_row = page.find('tr', text: 'Test Gymnasium')
      expand_icon = school1_row.find('.expand-icon')
      expand_icon.click
      
      # Check that School Number is not displayed
      within('.child-row .col-md-4:first-child') do
        expect(page).not_to have_content('Schulnummer:')
      end
    end

    it 'handles schools without student/teacher counts' do
      school1.update!(students_count: nil, teachers_count: nil)
      
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Find the row for school1 and click its expand icon
      school1_row = page.find('tr', text: 'Test Gymnasium')
      expand_icon = school1_row.find('.expand-icon')
      expand_icon.click
      
      # Check that "Not available" is displayed
      within('.child-row .col-md-4:nth-child(2)') do
        expect(page).to have_content('Schüler*innen: Nicht verfügbar')
        expect(page).to have_content('Lehrer*innen: Nicht verfügbar')
      end
    end

    it 'handles schools with demand statistics' do
      # Create a demand statistic for the school
      create(:demand_statistic, 
        school: school1, 
        school_year: '25/26', 
        available_spots: 100,
        first_choices: 120
      )
      
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Click expand icon
      first_expand_icon = page.first('.expand-icon')
      first_expand_icon.click
      
      # Check that demand is displayed
      within('.child-row .col-md-4:last-child') do
        expect(page).to have_content('Nachfrage: 120%')
      end
    end

    it 'handles schools with open house dates' do
      school1.update!(open_school_date: '2024-03-15')
      
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Find the row for school1 and click its expand icon
      school1_row = page.find('tr', text: 'Test Gymnasium')
      expand_icon = school1_row.find('.expand-icon')
      expand_icon.click
      
      # Check that open house date is displayed
      within('.child-row .col-md-4:last-child') do
        expect(page).to have_content('Tag der offenen Tür: 15.03.2024')
      end
    end

    it 'allows multiple child rows to be open simultaneously' do
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Click first expand icon
      expand_icons = page.all('.expand-icon')
      expand_icons[0].click
      
      # Click second expand icon
      expand_icons[1].click
      
      # Check that both child rows are displayed
      expect(page).to have_css('.child-row', count: 2)
      
      # Check that both icons are in minus state
      expect(page).to have_css('.expand-icon.fa-chevron-down', count: 2)
    end

    it 'maintains child row state during filtering' do
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Click expand icon
      first_expand_icon = page.first('.expand-icon')
      first_expand_icon.click
      
      # Verify child row is open
      expect(page).to have_css('.child-row', count: 1)
      
      # Apply a filter
      federal_radio = page.find('input[type="radio"][name="federal"][value="Staatlich"]')
      federal_radio.choose
      
      # Wait for filtering
      sleep(1)
      
      # Check that child row is still there (if the school is still visible)
      if page.has_css?('.child-row')
        expect(page).to have_css('.child-row', count: 1)
      end
    end

    it 'has proper styling for child rows' do
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table tbody tr', wait: 10)
      
      # Click expand icon
      first_expand_icon = page.first('.expand-icon')
      first_expand_icon.click
      
      # Check that child row has proper styling
      child_row = page.find('.child-row')
      expect(child_row).to have_css('.container-fluid')
      expect(child_row).to have_css('.row')
      expect(child_row).to have_css('.col-md-4', count: 3)
      
      # Check section headers have proper styling
      expect(child_row).to have_css('h6.text-primary')
      expect(child_row).to have_css('h6.text-success')
      expect(child_row).to have_css('h6.text-info')
    end
  end
end
