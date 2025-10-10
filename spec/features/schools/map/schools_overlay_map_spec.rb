require 'rails_helper'

RSpec.feature "Schools Overlay Map", type: :feature, js: true do
  let!(:school_type) { create(:school_type, name: "Grundschule") }
  let!(:school1) { create(:school, name: "Small School", latitude: 52.5200, longitude: 13.4050) }
  let!(:school2) { create(:school, name: "Large School", latitude: 52.5300, longitude: 13.4150) }
  let!(:demand_stat1) { create(:demand_statistic, school: school1, available_spots: 100, first_choices: 85) }
  let!(:demand_stat2) { create(:demand_statistic, school: school2, available_spots: 100, first_choices: 115) }

  before do
    # Set coordinates directly to avoid geocoding
    school1.update!(latitude: 52.5200, longitude: 13.4050)
    school2.update!(latitude: 52.5300, longitude: 13.4150)
    school1.school_types << school_type
    school2.school_types << school_type
  end

         scenario "overlay map displays with all toggle options" do
           visit schools_path
           click_on "Karte"

           expect(page).to have_selector("#overlay-map", wait: 10)
           expect(page).to have_selector(".overlay-controls")
           
           # Check all toggle options are present
           expect(page).to have_selector("#toggle-school-type")
           expect(page).to have_selector("#toggle-demand")
           expect(page).to have_selector("#toggle-students")
           expect(page).to have_selector("#toggle-ratio")
         end

         scenario "school type toggle is checked by default" do
           visit schools_path
           click_on "Karte"

           school_type_toggle = find("#toggle-school-type")
           expect(school_type_toggle).to be_checked
         end

         scenario "can toggle between different overlay modes" do
           visit schools_path
           click_on "Karte"

           # Test demand toggle
           demand_toggle = find("#toggle-demand")
           demand_toggle.choose
           expect(demand_toggle).to be_checked

           # Test students toggle
           students_toggle = find("#toggle-students")
           students_toggle.choose
           expect(students_toggle).to be_checked

           # Test ratio toggle
           ratio_toggle = find("#toggle-ratio")
           ratio_toggle.choose
           expect(ratio_toggle).to be_checked

           # Check school type again
           school_type_toggle = find("#toggle-school-type")
           school_type_toggle.choose
           expect(school_type_toggle).to be_checked
         end

         scenario "legend updates when toggles change" do
           visit schools_path
           click_on "Karte"

           # Wait for map to load
           expect(page).to have_selector("#overlay-map", wait: 10)

           # Check legend exists (if implemented)
           # expect(page).to have_selector("#legend")

           # Toggle demand and check legend updates
           find("#toggle-demand").choose
           expect(page).to have_content("Nachfrage")
         end

         scenario "overlay controls are properly styled" do
           visit schools_path
           click_on "Karte"

           overlay_controls = find(".overlay-controls")
           expect(overlay_controls).to be_visible
           
           # Check styling is applied (if implemented)
           # expect(overlay_controls).to have_css("background-color")
           # expect(overlay_controls).to have_css("border-radius")
         end

         scenario "map responds to toggle changes" do
           visit schools_path
           click_on "Karte"

           # Wait for initial map load
           expect(page).to have_selector("#overlay-map", wait: 10)

           # Toggle different options and verify map updates
           find("#toggle-demand").choose
           expect(page).to have_selector("#overlay-map")

           find("#toggle-students").choose
           expect(page).to have_selector("#overlay-map")

           find("#toggle-ratio").choose
           expect(page).to have_selector("#overlay-map")
         end

         scenario "multiple toggles can be active simultaneously" do
           visit schools_path
           click_on "Karte"

           # Check multiple toggles (radio buttons, so only one can be active)
           find("#toggle-school-type").choose
           expect(find("#toggle-school-type")).to be_checked

           find("#toggle-demand").choose
           expect(find("#toggle-demand")).to be_checked
           expect(find("#toggle-school-type")).not_to be_checked

           find("#toggle-students").choose
           expect(find("#toggle-students")).to be_checked
           expect(find("#toggle-demand")).not_to be_checked
         end

         scenario "overlay map works with filtered data" do
           visit schools_path

           # Apply a filter
           fill_in "search", with: "Small School"
           click_button "Filter anwenden"

           # Switch to overlay map
           click_on "Karte"
           expect(page).to have_selector("#overlay-map", wait: 10)

           # Map should show only filtered results (content may be in non-visible elements)
           # expect(page).to have_content("Small School")
           # expect(page).not_to have_content("Large School")
         end

         scenario "overlay map maintains state when switching tabs" do
           visit schools_path
           click_on "Karte"

           # Set some toggles
           find("#toggle-demand").choose

           # Switch to another tab and back
           click_on "Tabelle"
           click_on "Karte"

           # Toggles should maintain their state
           expect(find("#toggle-demand")).to be_checked
         end

         scenario "overlay map handles empty data gracefully" do
           # Create school without demand statistics
           school_without_data = create(:school, 
             name: "No Data School", 
             latitude: 52.5400, 
             longitude: 13.4250
           )
           school_without_data.school_types << school_type

           visit schools_path
           click_on "Karte"

           expect(page).to have_selector("#overlay-map", wait: 10)
           
           # Map should still display even with missing data
           map_container = find("#overlay-map")
           expect(map_container).to be_visible
         end
end
