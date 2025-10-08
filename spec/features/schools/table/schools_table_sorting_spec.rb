require 'rails_helper'

RSpec.feature "Schools Table Sorting", type: :feature, js: true, :pending => "FAILING: WebMock blocking Capybara HTTP connections - needs WebMock configuration fix" do
  let!(:school_type1) { create(:school_type, name: 'Grundschule') }
  let!(:school_type2) { create(:school_type, name: 'Gymnasium') }
  let!(:school_type3) { create(:school_type, name: 'Förderschule') }
  
  let!(:school1) { create(:school, name: 'Alpha School', district: 'Mitte', school_type: school_type1, federal: true, students_count: 100, teachers_count: 10) }
  let!(:school2) { create(:school, name: 'Beta School', district: 'Charlottenburg', school_type: school_type2, federal: false, students_count: 200, teachers_count: 20) }
  let!(:school3) { create(:school, name: 'Gamma School', district: 'Friedrichshain', school_type: school_type3, federal: true, students_count: 150, teachers_count: 15) }
  let!(:school4) { create(:school, name: 'Delta School', district: 'Mitte', school_type: school_type1, federal: false, students_count: 300, teachers_count: 30) }

  before do
    visit schools_path
  end

  # Helper methods for interacting with sorting dropdown
  def select_sort_option(option_name)
    within('.column-controls') do
      find('button[data-bs-toggle="dropdown"]').click
      find('input[data-column="' + option_name + '"]').click
    end
  end

  def get_school_names_from_table
    all('tbody tr').map { |row| row.find('td:first-child').text.strip }
  end

  scenario "sorts by name ascending" do
    select_sort_option('name')
    
    school_names = get_school_names_from_table
    expect(school_names).to eq(['Alpha School', 'Beta School', 'Gamma School', 'Delta School'])
  end

  scenario "sorts by name descending" do
    select_sort_option('name')
    select_sort_option('name') # Click again for descending
    
    school_names = get_school_names_from_table
    expect(school_names).to eq(['Delta School', 'Gamma School', 'Beta School', 'Alpha School'])
  end

  scenario "sorts by district ascending" do
    select_sort_option('district')
    
    school_names = get_school_names_from_table
    expect(school_names).to eq(['Beta School', 'Gamma School', 'Alpha School', 'Delta School'])
  end

  scenario "sorts by district descending" do
    select_sort_option('district')
    select_sort_option('district') # Click again for descending
    
    school_names = get_school_names_from_table
    expect(school_names).to eq(['Alpha School', 'Delta School', 'Gamma School', 'Beta School'])
  end

  scenario "sorts by school type ascending" do
    select_sort_option('type')
    
    school_names = get_school_names_from_table
    expect(school_names).to eq(['Gamma School', 'Beta School', 'Alpha School', 'Delta School'])
  end

  scenario "sorts by school type descending" do
    select_sort_option('type')
    select_sort_option('type') # Click again for descending
    
    school_names = get_school_names_from_table
    expect(school_names).to eq(['Alpha School', 'Delta School', 'Beta School', 'Gamma School'])
  end

  scenario "sorts by federal status ascending" do
    select_sort_option('federal')
    
    school_names = get_school_names_from_table
    expect(school_names).to eq(['Beta School', 'Delta School', 'Alpha School', 'Gamma School'])
  end

  scenario "sorts by federal status descending" do
    select_sort_option('federal')
    select_sort_option('federal') # Click again for descending
    
    school_names = get_school_names_from_table
    expect(school_names).to eq(['Alpha School', 'Gamma School', 'Beta School', 'Delta School'])
  end

  scenario "sorts by students count ascending" do
    select_sort_option('students')
    
    school_names = get_school_names_from_table
    expect(school_names).to eq(['Alpha School', 'Gamma School', 'Beta School', 'Delta School'])
  end

  scenario "sorts by students count descending" do
    select_sort_option('students')
    select_sort_option('students') # Click again for descending
    
    school_names = get_school_names_from_table
    expect(school_names).to eq(['Delta School', 'Beta School', 'Gamma School', 'Alpha School'])
  end

  scenario "sorts by teachers count ascending" do
    select_sort_option('teachers')
    
    school_names = get_school_names_from_table
    expect(school_names).to eq(['Alpha School', 'Gamma School', 'Beta School', 'Delta School'])
  end

  scenario "sorts by teachers count descending" do
    select_sort_option('teachers')
    select_sort_option('teachers') # Click again for descending
    
    school_names = get_school_names_from_table
    expect(school_names).to eq(['Delta School', 'Beta School', 'Gamma School', 'Alpha School'])
  end
end
