require 'rails_helper'

RSpec.describe SchoolsHelper, type: :helper do
  describe '#render_student_stats' do
    let(:school) { build(:school) }

    context 'when students_stats_data is present and valid' do
      before do
        school.students_stats_data = {
          "caption" => "Schülerschaft",
          "school_year" => "24/25",
          "source_url" => "https://example.com/stats",
          "columns" => [
            {"name" => "Jahrgangsstufe", "type" => "text", "align" => "left"},
            {"name" => "Schüler*innen", "type" => "number", "align" => "right"}
          ],
          "rows" => [
            ["Klasse 5", 120],
            ["Klasse 6", 115]
          ]
        }
      end

      it 'renders the structured JSON as HTML table' do
        result = helper.render_student_stats(school)
        
        expect(result).to include('Schülerschaft')
        expect(result).to include('Jahrgangsstufe')
        expect(result).to include('Schüler*innen')
        expect(result).to include('Klasse 5')
        expect(result).to include('120')
        expect(result).to include('Klasse 6')
        expect(result).to include('115')
        expect(result).to include('https://example.com/stats')
      end

      it 'calculates and displays total' do
        result = helper.render_student_stats(school)
        
        expect(result).to include('235') # 120 + 115
      end

      it 'returns html_safe string' do
        result = helper.render_student_stats(school)
        
        expect(result).to be_html_safe
      end
    end

    context 'when students_stats_data is not a Hash' do
      before do
        school.students_stats_data = []
      end

      it 'returns empty string' do
        result = helper.render_student_stats(school)
        
        expect(result).to eq('')
      end
    end

    context 'when students_stats_data is nil' do
      before do
        school.students_stats_data = nil
      end

      it 'returns empty string' do
        result = helper.render_student_stats(school)
        
        expect(result).to eq('')
      end
    end
  end

  describe '#render_teacher_stats' do
    let(:school) { build(:school) }

    context 'when teachers_stats_data is present and valid' do
      before do
        school.teachers_stats_data = {
          "caption" => "Personal 2024/25",
          "school_year" => "24/25",
          "source_url" => "https://example.com/teacher-stats",
          "columns" => [
            {"name" => "Bezeichnung", "type" => "text", "align" => "left"},
            {"name" => "Weiblich (in %)", "type" => "percent", "align" => "right"},
            {"name" => "Männlich (in %)", "type" => "percent", "align" => "right"},
            {"name" => "Insgesamt", "type" => "number", "align" => "right"}
          ],
          "rows" => [
            ["Lehramtsanwärter/in", 75, 25, 4],
            ["Lehrkräfte", 63, 38, 80]
          ],
          "totals" => ["Insgesamt", "63 %", "37 %", 84]
        }
      end

      it 'renders the structured JSON as HTML table' do
        result = helper.render_teacher_stats(school)
        
        expect(result).to include('Personal 2024/25')
        expect(result).to include('Bezeichnung')
        expect(result).to include('Weiblich (in %)')
        expect(result).to include('Männlich (in %)')
        expect(result).to include('Insgesamt')
        expect(result).to include('Lehramtsanwärter/in')
        expect(result).to include('75%')
        expect(result).to include('25%')
        expect(result).to include('4')
        expect(result).to include('Lehrkräfte')
        expect(result).to include('63%')
        expect(result).to include('38%')
        expect(result).to include('80')
      end

      it 'displays total row' do
        result = helper.render_teacher_stats(school)
        
        expect(result).to include('Insgesamt')
        expect(result).to include('84')
      end

      it 'includes source URL' do
        result = helper.render_teacher_stats(school)
        
        expect(result).to include('https://example.com/teacher-stats')
      end

      it 'returns html_safe string' do
        result = helper.render_teacher_stats(school)
        
        expect(result).to be_html_safe
      end
    end

    context 'when teachers_stats_data is not a Hash' do
      before do
        school.teachers_stats_data = []
      end

      it 'returns empty string' do
        result = helper.render_teacher_stats(school)
        
        expect(result).to eq('')
      end
    end

    context 'when teachers_stats_data is nil' do
      before do
        school.teachers_stats_data = nil
      end

      it 'returns empty string' do
        result = helper.render_teacher_stats(school)
        
        expect(result).to eq('')
      end
    end
  end

  describe '#render_table_from_structured_json' do
    context 'with basic two-column table' do
      let(:data) do
        {
          "caption" => "Test Table",
          "columns" => [
            {"name" => "Label", "type" => "text", "align" => "left"},
            {"name" => "Value", "type" => "number", "align" => "right"}
          ],
          "rows" => [
            ["Row 1", 100],
            ["Row 2", 200]
          ]
        }
      end

      it 'renders headers correctly' do
        result = helper.send(:render_table_from_structured_json, data)
        
        expect(result).to include('Label')
        expect(result).to include('Value')
      end

      it 'renders rows correctly' do
        result = helper.send(:render_table_from_structured_json, data)
        
        expect(result).to include('Row 1')
        expect(result).to include('100')
        expect(result).to include('Row 2')
        expect(result).to include('200')
      end

      it 'includes caption' do
        result = helper.send(:render_table_from_structured_json, data)
        
        expect(result).to include('Test Table')
      end
    end

    context 'with percent type columns' do
      let(:data) do
        {
          "columns" => [
            {"name" => "Category", "type" => "text", "align" => "left"},
            {"name" => "Percentage", "type" => "percent", "align" => "right"}
          ],
          "rows" => [
            ["Type A", 75]
          ]
        }
      end

      it 'appends % to percent values' do
        result = helper.send(:render_table_from_structured_json, data)
        
        expect(result).to include('75%')
      end
    end

    context 'with totals row' do
      let(:data) do
        {
          "columns" => [
            {"name" => "Item", "type" => "text", "align" => "left"},
            {"name" => "Count", "type" => "number", "align" => "right"}
          ],
          "rows" => [
            ["Item 1", 50],
            ["Item 2", 50]
          ],
          "totals" => ["Total", 100]
        }
      end

      it 'renders totals row when include_total is true' do
        result = helper.send(:render_table_from_structured_json, data, include_total: true)
        
        expect(result).to include('Total')
        expect(result).to include('100')
      end

      it 'does not render totals row when include_total is false' do
        result = helper.send(:render_table_from_structured_json, data, include_total: false)
        
        # Total row should not be present (but values might be in regular rows)
        expect(result.scan(/Total/).count).to eq(0)
      end
    end

    context 'with source URL' do
      let(:data) do
        {
          "source_url" => "https://example.com/source",
          "columns" => [
            {"name" => "Col", "type" => "text", "align" => "left"}
          ],
          "rows" => []
        }
      end

      it 'includes source link' do
        result = helper.send(:render_table_from_structured_json, data)
        
        expect(result).to include('Quelle:')
        expect(result).to include('https://example.com/source')
        expect(result).to include('target="_blank"')
      end
    end

    context 'with invalid data' do
      it 'returns empty string for nil' do
        result = helper.send(:render_table_from_structured_json, nil)
        
        expect(result).to eq('')
      end

      it 'returns empty string for non-Hash' do
        result = helper.send(:render_table_from_structured_json, [])
        
        expect(result).to eq('')
      end

      it 'returns empty string for Hash without columns' do
        result = helper.send(:render_table_from_structured_json, {"rows" => []})
        
        expect(result).to eq('')
      end

      it 'returns empty string for Hash without rows' do
        result = helper.send(:render_table_from_structured_json, {"columns" => []})
        
        expect(result).to eq('')
      end
    end
  end
end

