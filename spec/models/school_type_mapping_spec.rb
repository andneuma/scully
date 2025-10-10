require 'rails_helper'

RSpec.describe SchoolType, type: :model do
  describe 'ISS school type mapping' do
    describe '.map_school_type' do
    it 'should map ISS ohne Oberstufe to correct type' do
      result = SchoolType.map_school_type('Integrierte Sekundarschule (ohne gymnasialer Oberstufe)')
      expect(result).to eq('Integrierte Sekundarschule (ISS)')
    end

    it 'should map ISS mit Oberstufe to correct type' do
      result = SchoolType.map_school_type('Sekundarschule mit gymnasialer Oberstufe')
      expect(result).to eq('Integrierte Sekundarschule (ISS)')
    end

      it 'should map regular ISS to existing type' do
        result = SchoolType.map_school_type('Integrierte Sekundarschule')
        expect(result).to eq('Integrierte Sekundarschule (ISS)')
      end

      it 'should return nil for unmapped types' do
        result = SchoolType.map_school_type('Unknown School Type')
        expect(result).to be_nil
      end
    end

    describe '.should_import?' do
      it 'should import ISS ohne Oberstufe' do
        expect(SchoolType.should_import?('Integrierte Sekundarschule (ohne gymnasialer Oberstufe)')).to be true
      end

      it 'should import ISS mit Oberstufe' do
        expect(SchoolType.should_import?('Sekundarschule mit gymnasialer Oberstufe')).to be true
      end

      it 'should import regular ISS' do
        expect(SchoolType.should_import?('Integrierte Sekundarschule')).to be true
      end

      it 'should not import unknown types' do
        expect(SchoolType.should_import?('Unknown Type')).to be false
      end
    end

    describe 'mapping consistency' do
      it 'should have all ISS variants in mapping' do
        mapping = SchoolType::SCHOOL_TYPE_MAPPING
        
        expect(mapping).to include('Integrierte Sekundarschule (ohne gymnasialer Oberstufe)')
        expect(mapping).to include('Sekundarschule mit gymnasialer Oberstufe')
        expect(mapping).to include('Integrierte Sekundarschule')
      end

      it 'should map to same target type' do
        mapping = SchoolType::SCHOOL_TYPE_MAPPING
        
        ohne_target = mapping['Integrierte Sekundarschule (ohne gymnasialer Oberstufe)']
        mit_target = mapping['Sekundarschule mit gymnasialer Oberstufe']
        regular_target = mapping['Integrierte Sekundarschule']
        
        expect(ohne_target).to eq('Integrierte Sekundarschule (ISS)')
        expect(mit_target).to eq('Integrierte Sekundarschule (ISS)')
        expect(regular_target).to eq('Integrierte Sekundarschule (ISS)')
        
        # All targets should be the same (single ISS type)
        expect([ohne_target, mit_target, regular_target].uniq.length).to eq(1)
      end
    end
  end
end
