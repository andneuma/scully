require 'rails_helper'

RSpec.describe 'schools/index.html.haml', type: :view do
  let!(:school1) { create(:school, name: 'Gymnasium Berlin', district: 'Mitte', federal: true, latitude: 52.52, longitude: 13.405) }
  let!(:school2) { create(:school, name: 'Grundschule Hamburg', district: 'Altona', federal: false, latitude: 53.55, longitude: 9.99) }
  let!(:school_type1) { create(:school_type, name: 'Gymnasium') }
  let!(:school_type2) { create(:school_type, name: 'Grundschule') }

  before do
    school1.school_types << school_type1
    school2.school_types << school_type2
  end

  describe 'HTML structure' do
    it 'renders the schools index page' do
      render

      # Check basic structure
      expect(rendered).to include('Schulen')
      expect(rendered).to include('Filter')
      expect(rendered).to include('Tabelle')
      expect(rendered).to include('Karte')
    end

    it 'includes the schools datatable controller' do
      render
      expect(rendered).to include("data-controller='schools-datatable schools-map'")
    end

    it 'includes the map container with correct target' do
      render
      expect(rendered).to include("data-schools-map-target='mapContainer'")
    end

    it 'includes the schools table' do
      render
      expect(rendered).to include("id='schools-table'")
    end
  end

  describe 'Filter elements' do
    it 'includes federal filter' do
      render
      expect(rendered).to include("data-schools-datatable-target='federalFilter'")
    end

    it 'includes school type filter container' do
      render
      expect(rendered).to include("id='school-type-checkboxes'")
    end

    it 'includes district filter container' do
      render
      expect(rendered).to include("id='district-checkboxes'")
    end
  end

  describe 'Map debugging' do
    it 'has map container with proper styling' do
      render
      expect(rendered).to include('height: 600px')
      expect(rendered).to include('border: 1px solid #dee2e6')
    end

    it 'has both table and map visible (debug mode)' do
      render
      # Both should be visible in debug mode
      expect(rendered).to include('col-md-6') # Two columns side by side
    end
  end
end
