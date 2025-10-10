require 'rails_helper'

RSpec.feature "Schools Table Column Visibility - Filter Bar State", type: :feature, js: true do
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

  scenario "filter bar remains hidden when toggling columns" do
    # First, hide the filter bar
    click_link 'Filter ein-/ausblenden'
    
    # Verify filter bar is hidden
    expect(page).to have_css('#filterColumn', visible: false)
    expect(page).to have_css('#contentColumn.col-lg-12')
    
    # Now toggle a column (add federal column)
    click_button 'Spalten'
    check 'column-federal'
    
    # Wait for page reload and verify filter bar is still hidden
    expect(page).to have_css('#filterColumn', visible: false)
    expect(page).to have_css('#contentColumn.col-lg-12')
    
    # Verify the column was actually toggled
    expect(page).to have_css('th.column-federal:not(.d-none)')
  end

  scenario "filter bar remains visible when toggling columns" do
    # Filter bar should be visible by default
    expect(page).to have_css('#filterColumn', visible: true)
    expect(page).to have_css('#contentColumn.col-lg-9')
    
    # Toggle a column (add federal column)
    click_button 'Spalten'
    check 'column-federal'
    
    # Wait for page reload and verify filter bar is still visible
    expect(page).to have_css('#filterColumn', visible: true)
    expect(page).to have_css('#contentColumn.col-lg-9')
    
    # Verify the column was actually toggled
    expect(page).to have_css('th.column-federal:not(.d-none)')
  end

  scenario "filter bar state persists across multiple column toggles" do
    # Hide the filter bar
    click_link 'Filter ein-/ausblenden'
    expect(page).to have_css('#filterColumn', visible: false)
    
    # Toggle multiple columns
    click_button 'Spalten'
    check 'column-federal'
    
    # Wait for reload
    expect(page).to have_css('#filterColumn', visible: false)
    
    # Toggle another column
    click_button 'Spalten'
    check 'column-students'
    
    # Wait for reload and verify filter bar is still hidden
    expect(page).to have_css('#filterColumn', visible: false)
    expect(page).to have_css('#contentColumn.col-lg-12')
  end

  scenario "filter bar state is preserved when removing columns" do
    # Start with filter bar visible and a column enabled
    expect(page).to have_css('#filterColumn', visible: true)
    
    # Enable a column first
    click_button 'Spalten'
    check 'column-federal'
    
    # Wait for reload
    expect(page).to have_css('#filterColumn', visible: true)
    expect(page).to have_css('th.column-federal:not(.d-none)')
    
    # Now hide the filter bar
    click_link 'Filter ein-/ausblenden'
    expect(page).to have_css('#filterColumn', visible: false)
    
    # Remove the column
    click_button 'Spalten'
    uncheck 'column-federal'
    
    # Wait for reload and verify filter bar is still hidden
    expect(page).to have_css('#filterColumn', visible: false)
    expect(page).to have_css('#contentColumn.col-lg-12')
    expect(page).to have_css('th.column-federal.d-none', visible: :all)
  end
end
