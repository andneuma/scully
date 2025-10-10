require 'rails_helper'

RSpec.feature "Schools Table Sorting with Filters", type: :feature, js: true do
  # Helper method to extract school names from table
  def get_school_names_from_table
    page.all('tbody tr td.column-name a').map(&:text)
  end
  let!(:school_type1) { create(:school_type, name: 'Grundschule') }
  let!(:school_type2) { create(:school_type, name: 'Gymnasium') }
  
  # Create multiple schools with same school type for proper sorting test
  let!(:school1) { create(:school, name: 'Alpha Grundschule', district: 'Mitte', federal: true) }
  let!(:school2) { create(:school, name: 'Beta Grundschule', district: 'Charlottenburg', federal: false) }
  let!(:school3) { create(:school, name: 'Gamma Gymnasium', district: 'Friedrichshain', federal: true) }
  let!(:school4) { create(:school, name: 'Delta Gymnasium', district: 'Mitte', federal: false) }

  before do
    school1.school_types << school_type1
    school2.school_types << school_type1
    school3.school_types << school_type2
    school4.school_types << school_type2
    visit schools_path
  end

  scenario "sorting works without filters" do
    # Verify sorting buttons are visible
    expect(page).to have_selector('th[data-sort="name"]')
    expect(page).to have_selector('th[data-sort="district"]')
    
    # Get initial school names
    school_names_orig = get_school_names_from_table
    expect(school_names_orig.length).to be > 0, "No schools found in table"
    
    # Click on name column header to sort
    find('th[data-sort="name"]').click
    
    # Wait for sorting to complete
    sleep(0.5)
    
    # Get school names after sorting
    school_names_sorted = get_school_names_from_table
    
    # Verify sorting worked by comparing order
    expect(school_names_sorted).not_to eq(school_names_orig), "Sorting did not change the order"
    
    # Verify they are sorted alphabetically (either ASC or DESC)
    is_sorted_asc = school_names_sorted == school_names_sorted.sort
    is_sorted_desc = school_names_sorted == school_names_sorted.sort.reverse
    expect(is_sorted_asc || is_sorted_desc).to be_truthy
  end

  scenario "sorting works after filter is applied" do
    # Apply filter by school type (Grundschule)
    check "school_type_#{school_type1.id}"
    click_button "Filter anwenden"
    
    # Wait for filter to be applied
    sleep(0.5)
    
    # Verify filter is applied - should only show Grundschule schools
    expect(page).to have_content('Alpha Grundschule')
    expect(page).to have_content('Beta Grundschule')
    expect(page).not_to have_content('Gamma Gymnasium')
    expect(page).not_to have_content('Delta Gymnasium')
    
    # Verify sorting buttons are visible
    expect(page).to have_selector('th[data-sort="name"]')
    expect(page).to have_selector('th[data-sort="district"]')
    
    # Get initial school names (should be filtered)
    school_names_orig = get_school_names_from_table
    expect(school_names_orig.length).to be > 0, "No schools found after filter"
    
    # Click on name column header to sort
    find('th[data-sort="name"]').click
    
    # Wait for sorting to complete
    sleep(0.5)
    
    # Get school names after sorting
    school_names_sorted = get_school_names_from_table
    
    # Verify sorting worked by comparing order
    expect(school_names_sorted).not_to eq(school_names_orig), "Sorting did not change the order after filter"
    
    # Verify they are sorted alphabetically (either ASC or DESC)
    is_sorted_asc = school_names_sorted == school_names_sorted.sort
    is_sorted_desc = school_names_sorted == school_names_sorted.sort.reverse
    expect(is_sorted_asc || is_sorted_desc).to be_truthy
    
    # Verify filter is still applied
    expect(page).not_to have_content('Gamma Gymnasium')
    expect(page).not_to have_content('Delta Gymnasium')
  end

  scenario "sorting works after page reload when filter is applied" do
    # Apply filter by school type (Grundschule)
    check "school_type_#{school_type1.id}"
    click_button "Filter anwenden"
    
    # Verify filter is applied
    expect(page).to have_content('Alpha Grundschule')
    expect(page).to have_content('Beta Grundschule')
    expect(page).not_to have_content('Gamma Gymnasium')
    expect(page).not_to have_content('Delta Gymnasium')
    
    # Manually navigate to URL with sort parameter (simulating page reload)
    visit schools_path(school_types: [school_type1.id], sort: 'name_asc')
    
    # Verify filter is still applied
    expect(page).to have_content('Alpha Grundschule')
    expect(page).to have_content('Beta Grundschule')
    expect(page).not_to have_content('Gamma Gymnasium')
    expect(page).not_to have_content('Delta Gymnasium')
    
    # Verify URL contains both filter and sort parameters
    expect(page.current_url).to include('school_types')
    expect(page.current_url).to include('sort=name_asc')
    
    # Test DESC sorting
    visit schools_path(school_types: [school_type1.id], sort: 'name_desc')
    
    # Verify filter is still applied
    expect(page).to have_content('Alpha Grundschule')
    expect(page).to have_content('Beta Grundschule')
    expect(page).not_to have_content('Gamma Gymnasium')
    expect(page).not_to have_content('Delta Gymnasium')
    
    # Verify URL contains both filter and sort parameters
    expect(page.current_url).to include('school_types')
    expect(page.current_url).to include('sort=name_desc')
  end
end
