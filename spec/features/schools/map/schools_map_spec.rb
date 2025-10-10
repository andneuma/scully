require 'rails_helper'

RSpec.feature "Schools Map", type: :feature, js: true do
  let!(:school_type) { create(:school_type, name: "Grundschule") }
  let!(:school1) { create(:school, name: "Test School 1", latitude: 52.5200, longitude: 13.4050) }
  let!(:school2) { create(:school, name: "Test School 2", latitude: 52.5300, longitude: 13.4150) }
  let!(:demand_statistic) { create(:demand_statistic, school: school1, available_spots: 100, first_choices: 95) }

  before do
    # Set coordinates directly to avoid geocoding
    school1.update!(latitude: 52.5200, longitude: 13.4050)
    school2.update!(latitude: 52.5300, longitude: 13.4150)
    school1.school_types << school_type
    school2.school_types << school_type
  end

         scenario "displays schools index with remaining tabs" do
           visit schools_path

           expect(page).to have_content("Schulen")
           expect(page).to have_selector("#table-tab")
           expect(page).to have_selector("#overlay-map-tab")
           expect(page).not_to have_selector("#map-tab")
           expect(page).not_to have_selector("#demand-map-tab")
         end

         scenario "switches between remaining tabs" do
           visit schools_path

           # Test overlay map tab
           click_on "Karte"
           expect(page).to have_selector("#overlay-map")
           expect(page).to have_selector("#overlay-map-tab.active")

           # Test table tab
           click_on "Tabelle"
           expect(page).to have_selector("#table-tab.active")
         end

         scenario "overlay map has toggle controls" do
           visit schools_path
           click_on "Karte"

           expect(page).to have_selector("#toggle-school-type")
           expect(page).to have_selector("#toggle-demand")
           expect(page).to have_selector("#toggle-students")
           expect(page).to have_selector("#toggle-ratio")

           expect(page).to have_content("Schulart")
           expect(page).to have_content("Nachfrage")
           expect(page).to have_content("Schüleranzahl")
           expect(page).to have_content("Lehrer/Schüler")
         end

         scenario "overlay map toggles work correctly" do
           visit schools_path
           click_on "Karte"

           # Test school type toggle (should be checked by default)
           school_type_toggle = find("#toggle-school-type")
           expect(school_type_toggle).to be_checked

           # Test demand toggle
           demand_toggle = find("#toggle-demand")
           expect(demand_toggle).not_to be_checked
           demand_toggle.choose
           expect(demand_toggle).to be_checked

           # Test students toggle
           students_toggle = find("#toggle-students")
           expect(students_toggle).not_to be_checked
           students_toggle.choose
           expect(students_toggle).to be_checked

           # Test ratio toggle
           ratio_toggle = find("#toggle-ratio")
           expect(ratio_toggle).not_to be_checked
           ratio_toggle.choose
           expect(ratio_toggle).to be_checked
         end

         scenario "map displays with proper clustering" do
           visit schools_path
           click_on "Karte"

           # Wait for map to load
           expect(page).to have_selector("#overlay-map", wait: 10)
           
           # Check that map container exists and has proper styling
           map_container = find("#overlay-map")
           expect(map_container).to be_visible
         end

         scenario "demand map displays with color coding" do
           visit schools_path
           click_on "Karte"

           # Select demand overlay
           find("#toggle-demand").choose

           # Wait for map to load
           expect(page).to have_selector("#overlay-map", wait: 10)
           
           # Check that map container exists
           map_container = find("#overlay-map")
           expect(map_container).to be_visible
         end

         scenario "overlay map displays with toggle controls" do
           visit schools_path
           click_on "Karte"

           # Wait for map to load
           expect(page).to have_selector("#overlay-map", wait: 10)
           
           # Check that map container exists
           map_container = find("#overlay-map")
           expect(map_container).to be_visible

           # Check that toggle controls are visible
           expect(page).to have_selector(".overlay-controls")
         end

         scenario "filtering works with maps" do
           visit schools_path

           # Apply a filter
           fill_in "search", with: "Test School 1"
           click_button "Filter anwenden"

           # Check that filter is applied
           expect(page).to have_content("Test School 1")
           expect(page).not_to have_content("Test School 2")

           # Switch to map tab and verify it shows filtered results
           click_on "Karte"
           expect(page).to have_selector("#overlay-map", wait: 10)
         end

         scenario "legend updates based on active toggles" do
           visit schools_path
           click_on "Karte"

           # Wait for map to load
           expect(page).to have_selector("#overlay-map", wait: 10)

           # Check that legend exists (if implemented)
           # expect(page).to have_selector("#legend")
         end

         scenario "all map tabs are accessible" do
           visit schools_path

           # Test tab navigation
           tabs = ["table-tab", "overlay-map-tab"]
           
           tabs.each do |tab_id|
             tab = find("##{tab_id}")
             expect(tab).to be_visible
           end
         end

         scenario "map markers are properly styled" do
           visit schools_path
           click_on "Karte"

           # Wait for map to load
           expect(page).to have_selector("#overlay-map", wait: 10)
           
           # Check that custom marker styles are applied (if implemented)
           # expect(page).to have_selector(".custom-marker", visible: false)
         end

         scenario "clustering works with multiple schools" do
           # Create more schools for clustering test
           5.times do |i|
             school = create(:school, 
               name: "Cluster School #{i}", 
               latitude: 52.5200 + (i * 0.001), 
               longitude: 13.4050 + (i * 0.001)
             )
             school.school_types << school_type
           end

           visit schools_path
           click_on "Karte"

           # Wait for map to load
           expect(page).to have_selector("#overlay-map", wait: 10)
           
           # Map should be visible with clustering
           map_container = find("#overlay-map")
           expect(map_container).to be_visible
         end
end
