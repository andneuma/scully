require 'rails_helper'

RSpec.feature "Schools Table Column Visibility", type: :feature, js: true do
  let!(:school_type) { create(:school_type, name: 'Gymnasium') }
  let!(:school) { create(:school, 
    name: 'Test School', 
    district: 'Mitte', 
    federal: true,
    students_count: 100,
    teachers_count: 10
  ) }
  
  before do
    school.school_types << school_type
    visit schools_path
  end

  scenario "shows default visible columns" do
    # Verify default columns are visible (name, district, type)
    within('table thead') do
      expect(page).to have_css('th.column-name:not(.d-none)')
      expect(page).to have_css('th.column-district:not(.d-none)')
      expect(page).to have_css('th.column-type:not(.d-none)')
    end
    
    # Verify default hidden columns (federal, students, teachers, demand, open_house_date)
    within('table thead') do
      expect(page).to have_css('th.column-federal.d-none', visible: :all)
      expect(page).to have_css('th.column-students.d-none', visible: :all)
    end
  end

  scenario "toggles columns on (adding columns)" do
    # Open column visibility dropdown
    click_button 'Spalten'
    
    # Check the federal column checkbox
    check 'column-federal'
    
    # Wait for page reload and verify column is now visible
    expect(page).to have_css('th.column-federal:not(.d-none)')
    expect(page).to have_css('td.column-federal:not(.d-none)')
  end

  scenario "toggles columns off (removing columns)" do
    # First, enable a column
    visit schools_path(columns: ['name', 'district', 'type', 'federal'])
    
    # Verify federal column is visible
    expect(page).to have_css('th.column-federal:not(.d-none)')
    
    # Open column visibility dropdown
    click_button 'Spalten'
    
    # Uncheck the federal column checkbox
    uncheck 'column-federal'
    
    # Wait for page reload and verify column is now hidden
    expect(page).to have_css('th.column-federal.d-none', visible: :all)
    expect(page).to have_css('td.column-federal.d-none', visible: :all)
  end

  scenario "prevents removing the last visible column" do
    # Start with only one column visible
    visit schools_path(columns: ['name'])
    
    # Open column visibility dropdown
    click_button 'Spalten'
    
    # Try to uncheck the last visible column
    find('#column-name').click
    
    # Verify checkbox is still checked (prevented by JS)
    expect(find('#column-name')).to be_checked
  end
end

