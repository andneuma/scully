require 'rails_helper'

RSpec.describe SchoolTypeDegree, type: :model do
  describe 'associations' do
    it { should belong_to(:school_type) }
    it { should belong_to(:degree) }
  end

  describe 'validations' do
    let!(:school_type) { create(:school_type) }
    let!(:degree) { create(:degree) }
    subject { build(:school_type_degree, school_type: school_type, degree: degree) }
    
    it { should validate_uniqueness_of(:school_type_id).scoped_to(:degree_id) }
  end

  describe 'ISS degree associations' do
    let!(:iss_with_oberstufe) { SchoolType.create!(name: 'Integrierte Sekundarschule (mit Oberstufe)', text: 'ISS with Abitur capability') }
    let!(:iss_without_oberstufe) { SchoolType.create!(name: 'Integrierte Sekundarschule (ohne Oberstufe)', text: 'ISS without Abitur capability') }
    
    let!(:abitur) { Degree.create!(abbreviation: 'Abitur', name: 'Allgemeine Hochschulreife') }
    let!(:msa) { Degree.create!(abbreviation: 'MSA', name: 'Mittlerer Schulabschluss') }
    let!(:ebbr) { Degree.create!(abbreviation: 'EBBR', name: 'Erweiterte Berufsbildungsreife') }
    let!(:bbr) { Degree.create!(abbreviation: 'BBR', name: 'Berufsbildungsreife') }

    describe 'ISS with Oberstufe degrees' do
      before do
        # ISS with Oberstufe can offer all degrees including Abitur
        SchoolTypeDegree.create!(school_type: iss_with_oberstufe, degree: abitur)
        SchoolTypeDegree.create!(school_type: iss_with_oberstufe, degree: msa)
        SchoolTypeDegree.create!(school_type: iss_with_oberstufe, degree: ebbr)
        SchoolTypeDegree.create!(school_type: iss_with_oberstufe, degree: bbr)
      end

      it 'should have all degrees including Abitur' do
        expect(iss_with_oberstufe.degrees).to contain_exactly(abitur, msa, ebbr, bbr)
        expect(iss_with_oberstufe.degrees).to include(abitur)
      end

      it 'should be able to offer Abitur' do
        expect(iss_with_oberstufe.degrees.pluck(:abbreviation)).to include('Abitur')
      end
    end

    describe 'ISS without Oberstufe degrees' do
      before do
        # ISS without Oberstufe can offer all degrees EXCEPT Abitur
        SchoolTypeDegree.create!(school_type: iss_without_oberstufe, degree: msa)
        SchoolTypeDegree.create!(school_type: iss_without_oberstufe, degree: ebbr)
        SchoolTypeDegree.create!(school_type: iss_without_oberstufe, degree: bbr)
      end

      it 'should have degrees but not Abitur' do
        expect(iss_without_oberstufe.degrees).to contain_exactly(msa, ebbr, bbr)
        expect(iss_without_oberstufe.degrees).not_to include(abitur)
      end

      it 'should not be able to offer Abitur' do
        expect(iss_without_oberstufe.degrees.pluck(:abbreviation)).not_to include('Abitur')
      end
    end

    describe 'degree availability comparison' do
      before do
        # Set up both school types with their respective degrees
        SchoolTypeDegree.create!(school_type: iss_with_oberstufe, degree: abitur)
        SchoolTypeDegree.create!(school_type: iss_with_oberstufe, degree: msa)
        SchoolTypeDegree.create!(school_type: iss_with_oberstufe, degree: ebbr)
        SchoolTypeDegree.create!(school_type: iss_with_oberstufe, degree: bbr)

        SchoolTypeDegree.create!(school_type: iss_without_oberstufe, degree: msa)
        SchoolTypeDegree.create!(school_type: iss_without_oberstufe, degree: ebbr)
        SchoolTypeDegree.create!(school_type: iss_without_oberstufe, degree: bbr)
      end

      it 'should have different degree sets' do
        expect(iss_with_oberstufe.degrees.count).to eq(4)
        expect(iss_without_oberstufe.degrees.count).to eq(3)
      end

      it 'should share common degrees' do
        common_degrees = iss_with_oberstufe.degrees & iss_without_oberstufe.degrees
        expect(common_degrees.pluck(:abbreviation)).to contain_exactly('MSA', 'EBBR', 'BBR')
      end

      it 'should have Abitur as the distinguishing degree' do
        oberstufe_only = iss_with_oberstufe.degrees - iss_without_oberstufe.degrees
        expect(oberstufe_only.pluck(:abbreviation)).to contain_exactly('Abitur')
      end
    end
  end
end