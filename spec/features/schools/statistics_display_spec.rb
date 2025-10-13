require 'rails_helper'

RSpec.describe 'School Statistics Display', type: :feature do
  let(:school) { create(:school) }
  
  before do
    school.update!(
      students_stats_data: {
        "caption" => "Schülerschaft 2024/25",
        "school_year" => "24/25",
        "source_url" => "https://example.com/students",
        "columns" => [
          {"name" => "Jahrgangsstufe", "type" => "text", "align" => "left"},
          {"name" => "Schüler*innen", "type" => "number", "align" => "right"}
        ],
        "rows" => [
          ["Jahrgangsstufe 7", 95],
          ["Jahrgangsstufe 8", 88],
          ["Jahrgangsstufe 9", 92]
        ]
      },
      teachers_stats_data: {
        "caption" => "Personal 2024/25",
        "school_year" => "24/25",
        "source_url" => "https://example.com/teachers",
        "columns" => [
          {"name" => "Bezeichnung", "type" => "text", "align" => "left"},
          {"name" => "Weiblich (in %)", "type" => "percent", "align" => "right"},
          {"name" => "Männlich (in %)", "type" => "percent", "align" => "right"},
          {"name" => "Insgesamt", "type" => "number", "align" => "right"}
        ],
        "rows" => [
          ["Lehrer", "65%", "35%", 50],
          ["Referendare", "70%", "30%", 10]
        ],
        "totals" => ["Insgesamt", "66%", "34%", 60]
      }
    )
  end
  
  describe 'school detail page' do
    before do
      visit school_path(school)
    end
    
    it 'displays student statistics section' do
      expect(page).to have_content('Schülerschaft 2024/25')
      expect(page).to have_content('Jahrgangsstufe 7')
      expect(page).to have_content('95')
      expect(page).to have_content('Jahrgangsstufe 8')
      expect(page).to have_content('88')
      expect(page).to have_content('Jahrgangsstufe 9')
      expect(page).to have_content('92')
    end
    
    it 'displays teacher statistics section' do
      expect(page).to have_content('Personal 2024/25')
      expect(page).to have_content('Lehrer')
      expect(page).to have_content('65%')
      expect(page).to have_content('35%')
      expect(page).to have_content('50')
      expect(page).to have_content('Referendare')
      expect(page).to have_content('70%')
      expect(page).to have_content('30%')
      expect(page).to have_content('10')
    end
    
    it 'shows statistics data correctly' do
      expect(page).to have_content('Schülerschaft 2024/25')
      expect(page).to have_content('Jahrgangsstufe 7')
      expect(page).to have_content('95')
      expect(page).to have_content('Jahrgangsstufe 8')
      expect(page).to have_content('88')
      expect(page).to have_content('Jahrgangsstufe 9')
      expect(page).to have_content('92')
    end
  end
  
  describe 'school without statistics' do
    before do
      school.update!(
        students_stats_data: nil,
        teachers_stats_data: nil
      )
      visit school_path(school)
    end
    
    it 'shows appropriate no data messages' do
      expect(page).to have_content('Noch keine Schüler*innenzahlen verfügbar')
      expect(page).to have_content('Noch keine Personaldaten verfügbar')
    end
  end
  
  describe 'school with partial statistics' do
    before do
      school.update!(
        students_stats_data: {
          "caption" => "Schülerschaft 2024/25",
          "columns" => [
            {"name" => "Jahrgangsstufe", "type" => "text", "align" => "left"},
            {"name" => "Schüler*innen", "type" => "number", "align" => "right"}
          ],
          "rows" => [["Jahrgangsstufe 7", 95]]
        },
        teachers_stats_data: nil
      )
      visit school_path(school)
    end
    
    it 'displays available statistics and no data message for missing ones' do
      expect(page).to have_content('Schülerschaft 2024/25')
      expect(page).to have_content('Jahrgangsstufe 7')
      expect(page).to have_content('95')
      expect(page).to have_content('Noch keine Personaldaten verfügbar')
    end
  end
end
