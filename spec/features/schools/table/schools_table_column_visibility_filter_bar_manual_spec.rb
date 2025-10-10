require 'rails_helper'

RSpec.feature "Schools Table Column Visibility - Filter Bar State (Manual)", type: :feature, js: true do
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
  end

  scenario "filter bar is hidden when filter_hidden=true parameter is present" do
    # Visit page with filter_hidden=true parameter
    visit schools_path(filter_hidden: 'true')
    
    # Verify filter bar is hidden
    expect(page).to have_css('#filterColumn', visible: false)
    expect(page).to have_css('#contentColumn.col-lg-12')
  end

  scenario "filter bar is visible when filter_hidden parameter is not present" do
    # Visit page without filter_hidden parameter
    visit schools_path
    
    # Verify filter bar is visible
    expect(page).to have_css('#filterColumn', visible: true)
    expect(page).to have_css('#contentColumn.col-lg-9')
  end

  scenario "filter bar state is preserved when toggling columns with filter_hidden=true" do
    # Visit page with filter_hidden=true and some columns
    visit schools_path(filter_hidden: 'true', columns: ['name', 'district', 'type', 'federal'])
    
    # Verify filter bar is hidden
    expect(page).to have_css('#filterColumn', visible: false)
    expect(page).to have_css('#contentColumn.col-lg-12')
    
    # Verify federal column is visible
    expect(page).to have_css('th.column-federal:not(.d-none)')
  end

  scenario "filter bar state is preserved when toggling columns with filter_hidden=false" do
    # Visit page with filter_hidden=false and some columns
    visit schools_path(filter_hidden: 'false', columns: ['name', 'district', 'type', 'federal'])
    
    # Verify filter bar is visible
    expect(page).to have_css('#filterColumn', visible: true)
    expect(page).to have_css('#contentColumn.col-lg-9')
    
    # Verify federal column is visible
    expect(page).to have_css('th.column-federal:not(.d-none)')
  end
end
