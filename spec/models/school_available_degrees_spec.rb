require 'rails_helper'

RSpec.describe School, type: :model do
  describe '#available_degrees' do
    let!(:school) { create(:school) }
    let!(:abitur) { create(:degree, abbreviation: 'Abitur', name: 'Allgemeine Hochschulreife') }
    let!(:msa) { create(:degree, abbreviation: 'MSA', name: 'Mittlerer Schulabschluss') }
    let!(:ebbr) { create(:degree, abbreviation: 'EBBR', name: 'Erweiterte Berufsbildungsreife') }
    let!(:bbr) { create(:degree, abbreviation: 'BBR', name: 'Berufsbildungsreife') }

    describe 'without degrees_override' do
      it 'returns school degrees when school has degrees assigned' do
        school.degrees << [abitur, msa]
        expect(school.available_degrees).to contain_exactly(abitur, msa)
      end

      it 'returns empty array when school has no degrees' do
        expect(school.available_degrees).to be_empty
      end
    end

    describe 'with degrees_override' do
      before do
        school.degrees << [abitur, msa]
      end

      it 'returns override degrees instead of school degrees' do
        school.degrees_override = [ebbr.id, bbr.id]
        school.save!

        expect(school.available_degrees).to contain_exactly(ebbr, bbr)
        expect(school.available_degrees).not_to include(abitur, msa)
      end

      it 'returns school degrees when override is empty' do
        school.degrees_override = []
        school.save!

        expect(school.available_degrees).to contain_exactly(abitur, msa)
      end

      it 'returns school degrees when override is nil' do
        school.degrees_override = nil
        school.save!

        expect(school.available_degrees).to contain_exactly(abitur, msa)
      end
    end

    describe 'degree associations' do
      it 'should update available_degrees when degrees are added' do
        expect(school.available_degrees).to be_empty
        
        school.degrees << abitur
        expect(school.available_degrees).to include(abitur)
      end

      it 'should update available_degrees when degrees are removed' do
        school.degrees << [abitur, msa]
        expect(school.available_degrees).to include(abitur, msa)
        
        school.degrees.delete(abitur)
        expect(school.available_degrees).to include(msa)
        expect(school.available_degrees).not_to include(abitur)
      end
    end
  end
end
