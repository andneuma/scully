require 'rails_helper'

RSpec.feature "Schools Table Filtering", type: :feature, js: true, :pending => "FAILING: WebMock blocking Capybara HTTP connections - needs WebMock configuration fix" do
  let!(:district1) { 'Mitte' }
  let!(:district2) { 'Charlottenburg' }
  let!(:district3) { 'Friedrichshain' }
  
  let!(:school_type1) { create(:school_type, name: 'Grundschule') }
  let!(:school_type2) { create(:school_type, name: 'Gymnasium') }
  let!(:school_type3) { create(:school_type, name: 'Förderschule') }
  
  let!(:school1) { create(:school, name: 'Alpha School', district: district1, school_type: school_type1, federal: true) }
  let!(:school2) { create(:school, name: 'Beta School', district: district2, school_type: school_type2, federal: false) }
  let!(:school3) { create(:school, name: 'Gamma School', district: district3, school_type: school_type3, federal: true) }
  let!(:school4) { create(:school, name: 'Delta School', district: district1, school_type: school_type1, federal: false) }
  let!(:school5) { create(:school, name: 'Echo School', district: district2, school_type: school_type2, federal: true) }
  let!(:school6) { create(:school, name: 'Foxtrot School', district: district3, school_type: school_type3, federal: false) }

  before do
    visit schools_path
  end

  scenario "displays all schools by default" do
    expect(page).to have_content('Alpha School')
    expect(page).to have_content('Beta School')
    expect(page).to have_content('Gamma School')
    expect(page).to have_content('Delta School')
    expect(page).to have_content('Echo School')
    expect(page).to have_content('Foxtrot School')
  end

  scenario "filters by district" do
    select district1, from: 'district'
    click_button 'Filter'
    
    expect(page).to have_content('Alpha School')
    expect(page).to have_content('Delta School')
    expect(page).not_to have_content('Beta School')
    expect(page).not_to have_content('Gamma School')
  end

  scenario "filters by school type" do
    select school_type1.name, from: 'school_type_id'
    click_button 'Filter'
    
    expect(page).to have_content('Alpha School')
    expect(page).to have_content('Delta School')
    expect(page).not_to have_content('Beta School')
    expect(page).not_to have_content('Gamma School')
  end

  scenario "filters by federal status (state schools)" do
    check 'federal_state'
    click_button 'Filter'
    
    expect(page).to have_content('Alpha School')
    expect(page).to have_content('Gamma School')
    expect(page).to have_content('Echo School')
    expect(page).not_to have_content('Beta School')
    expect(page).not_to have_content('Delta School')
    expect(page).not_to have_content('Foxtrot School')
  end

  scenario "filters by federal status (private schools)" do
    check 'federal_private'
    click_button 'Filter'
    
    expect(page).to have_content('Beta School')
    expect(page).to have_content('Delta School')
    expect(page).to have_content('Foxtrot School')
    expect(page).not_to have_content('Alpha School')
    expect(page).not_to have_content('Gamma School')
    expect(page).not_to have_content('Echo School')
  end

  scenario "combines multiple filters" do
    select district1, from: 'district'
    check 'federal_state'
    click_button 'Filter'
    
    expect(page).to have_content('Alpha School')
    expect(page).not_to have_content('Beta School')
    expect(page).not_to have_content('Gamma School')
    expect(page).not_to have_content('Delta School')
  end

  scenario "clears filters" do
    select district1, from: 'district'
    click_button 'Filter'
    
    expect(page).to have_content('Alpha School')
    expect(page).not_to have_content('Beta School')
    
    click_button 'Clear Filters'
    
    expect(page).to have_content('Alpha School')
    expect(page).to have_content('Beta School')
    expect(page).to have_content('Gamma School')
    expect(page).to have_content('Delta School')
    expect(page).to have_content('Echo School')
    expect(page).to have_content('Foxtrot School')
  end
end
