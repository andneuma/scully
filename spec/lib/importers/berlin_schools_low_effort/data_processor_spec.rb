require 'rails_helper'

RSpec.describe Importers::BerlinSchoolsLowEffort::DataProcessor do
  let(:processor) { described_class.new }
  
  describe '#find_school_type' do
    let!(:iss_with_oberstufe) { SchoolType.create!(name: 'Integrierte Sekundarschule (mit Oberstufe)', text: 'ISS with Abitur') }
    let!(:iss_without_oberstufe) { SchoolType.create!(name: 'Integrierte Sekundarschule (ohne Oberstufe)', text: 'ISS without Abitur') }
    let!(:regular_iss) { SchoolType.create!(name: 'Integrierte Sekundarschule (ISS)', text: 'Regular ISS') }

    it 'should find existing school type' do
      result = processor.send(:find_school_type, 'Integrierte Sekundarschule (mit Oberstufe)')
      expect(result).to eq(iss_with_oberstufe)
    end

    it 'should create new school type if not found' do
      expect {
        result = processor.send(:find_school_type, 'New School Type')
      }.to change(SchoolType, :count).by(1)
      
      new_type = SchoolType.find_by(name: 'New School Type')
      expect(new_type).to be_present
      expect(new_type.text).to eq('Imported from berlin.de')
    end

    it 'should handle case insensitive search' do
      result = processor.send(:find_school_type, 'integrierte sekundarschule (mit oberstufe)')
      expect(result).to eq(iss_with_oberstufe)
    end

    it 'should return nil for blank input' do
      result = processor.send(:find_school_type, nil)
      expect(result).to be_nil
      
      result = processor.send(:find_school_type, '')
      expect(result).to be_nil
      
      result = processor.send(:find_school_type, '   ')
      expect(result).to be_nil
    end
  end

  describe '#process_school with multiple school types' do
    let!(:iss_type) { SchoolType.create!(name: 'Integrierte Sekundarschule (ISS)', text: 'ISS') }
    let!(:gemeinschaft_type) { SchoolType.create!(name: 'Gemeinschaftsschule', text: 'Gemeinschaftsschule') }
    
    let(:school_data) do
      {
        name: 'Test School',
        school_type: 'Integrierte Sekundarschule (ISS)',
        address: 'Test Address',
        school_website: 'https://example.com',
        federal: true
      }
    end

    it 'creates new school with school type association' do
      expect { processor.process_school(school_data) }.to change(School, :count).by(1)
      
      school = School.find_by(name: 'Test School')
      expect(school.school_types).to include(iss_type)
      expect(school.school_types.count).to eq(1)
    end

    it 'adds additional school type to existing school' do
      # Create school with first type
      processor.process_school(school_data)
      school = School.find_by(name: 'Test School')
      expect(school.school_types).to include(iss_type)
      
      # Process same school with different type
      school_data[:school_type] = 'Gemeinschaftsschule'
      expect { processor.process_school(school_data) }.not_to change(School, :count)
      
      school.reload
      expect(school.school_types).to include(iss_type, gemeinschaft_type)
      expect(school.school_types.count).to eq(2)
    end

    it 'does not create duplicate school type associations' do
      # Create school with first type
      processor.process_school(school_data)
      school = School.find_by(name: 'Test School')
      
      # Process same school with same type again
      expect { processor.process_school(school_data) }.not_to change(SchoolSchoolType, :count)
      
      school.reload
      expect(school.school_types).to include(iss_type)
      expect(school.school_types.count).to eq(1)
    end

    it 'assigns degrees correctly for multiple school types' do
      # Create degrees
      abitur = Degree.create!(abbreviation: 'Abitur', name: 'Allgemeine Hochschulreife')
      msa = Degree.create!(abbreviation: 'MSA', name: 'Mittlerer Schulabschluss')
      
      # First import as ISS
      processor.process_school(school_data)
      school = School.find_by(name: 'Test School')
      expect(school.degrees).to include(abitur, msa)
      
      # Add Gemeinschaftsschule type
      school_data[:school_type] = 'Gemeinschaftsschule'
      processor.process_school(school_data)
      
      school.reload
      expect(school.school_types.count).to eq(2)
      expect(school.degrees).to include(abitur, msa)
    end
  end

  describe '#process_school' do
    let!(:school_type) { SchoolType.create!(name: 'Gymnasium', text: 'Test') }
    let(:school_data) do
      {
        name: 'Test School',
        school_type: 'Gymnasium',
        address: 'Test Address',
        school_website: 'https://example.com',
        federal: true
      }
    end

    it 'should create school with correct school type' do
      expect {
        processor.process_school(school_data)
      }.to change(School, :count).by(1)
      
      school = School.find_by(name: 'Test School')
      expect(school.school_types).to include(school_type)
      expect(school.federal).to be true
    end

    it 'should handle ISS ohne Oberstufe school type' do
      # Create the mapped school type that will be found
      iss_without_oberstufe = SchoolType.find_or_create_by(name: 'Integrierte Sekundarschule (ISS)') do |st|
        st.text = 'ISS'
      end
      
      school_data[:school_type] = 'Integrierte Sekundarschule (ohne gymnasialer Oberstufe)'
      
      processor.process_school(school_data)
      
      school = School.find_by(name: 'Test School')
      expect(school).to be_present
      expect(school.school_types).to include(iss_without_oberstufe)
    end

    it 'should handle ISS mit Oberstufe school type' do
      # Create the mapped school type that will be found
      iss_with_oberstufe = SchoolType.find_or_create_by(name: 'Integrierte Sekundarschule (ISS)') do |st|
        st.text = 'ISS'
      end
      
      school_data[:school_type] = 'Sekundarschule mit gymnasialer Oberstufe'
      
      processor.process_school(school_data)
      
      school = School.find_by(name: 'Test School')
      expect(school).to be_present
      expect(school.school_types).to include(iss_with_oberstufe)
    end
  end
end
