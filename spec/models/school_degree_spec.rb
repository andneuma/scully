require 'rails_helper'

RSpec.describe School, type: :model do
  describe 'degree associations' do
    let!(:school) { create(:school) }
    let!(:abitur) { create(:degree, abbreviation: 'Abitur', name: 'Allgemeine Hochschulreife') }
    let!(:msa) { create(:degree, abbreviation: 'MSA', name: 'Mittlerer Schulabschluss') }
    let!(:ebbr) { create(:degree, abbreviation: 'EBBR', name: 'Erweiterte Berufsbildungsreife') }
    let!(:bbr) { create(:degree, abbreviation: 'BBR', name: 'Berufsbildungsreife') }

    describe 'ISS with Oberstufe degrees' do
      before do
        # ISS with Oberstufe can offer all degrees including Abitur
        school.degrees << [abitur, msa, ebbr, bbr]
      end

      it 'should have all degrees including Abitur' do
        expect(school.degrees).to contain_exactly(abitur, msa, ebbr, bbr)
        expect(school.degrees).to include(abitur)
      end

      it 'should be able to offer Abitur' do
        expect(school.degrees.pluck(:abbreviation)).to include('Abitur')
      end

      it 'should have has_abitur capability' do
        expect(school.has_abitur?).to be true
      end
    end

    describe 'ISS without Oberstufe degrees' do
      before do
        # ISS without Oberstufe can offer all degrees EXCEPT Abitur
        school.degrees << [msa, ebbr, bbr]
      end

      it 'should have degrees but not Abitur' do
        expect(school.degrees).to contain_exactly(msa, ebbr, bbr)
        expect(school.degrees).not_to include(abitur)
      end

      it 'should not be able to offer Abitur' do
        expect(school.degrees.pluck(:abbreviation)).not_to include('Abitur')
      end

      it 'should not have has_abitur capability' do
        expect(school.has_abitur?).to be false
      end
    end

    describe 'degree management' do
      it 'should add degrees to school' do
        school.degrees << abitur
        expect(school.degrees).to include(abitur)
      end

      it 'should remove degrees from school' do
        school.degrees << abitur
        school.degrees.delete(abitur)
        expect(school.degrees).not_to include(abitur)
      end

      it 'should update has_abitur when Abitur degree is added/removed' do
        expect(school.has_abitur?).to be false
        
        school.degrees << abitur
        school.reload
        expect(school.has_abitur?).to be true
        
        school.degrees.delete(abitur)
        school.reload
        expect(school.has_abitur?).to be false
      end
    end
  end
end
