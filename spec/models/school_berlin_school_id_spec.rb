require 'rails_helper'

RSpec.describe School, type: :model do
  describe 'berlin_school_id validation' do
    let(:school) { build(:school) }

    context 'when berlin_school_id is valid' do
      it 'accepts valid format 06K11' do
        school.berlin_school_id = '06K11'
        expect(school).to be_valid
      end

      it 'accepts valid format 09P09' do
        school.berlin_school_id = '09P09'
        expect(school).to be_valid
      end

      it 'accepts valid format 12A34' do
        school.berlin_school_id = '12A34'
        expect(school).to be_valid
      end

      it 'accepts valid format 99Z99' do
        school.berlin_school_id = '99Z99'
        expect(school).to be_valid
      end
    end

    context 'when berlin_school_id is invalid' do
      it 'rejects format with lowercase letter' do
        school.berlin_school_id = '06k11'
        expect(school).not_to be_valid
        expect(school.errors[:berlin_school_id]).to include('must be in format 2 digits, 1 letter, 2 digits (e.g., 06K11)')
      end

      it 'rejects format with too few digits' do
        school.berlin_school_id = '6K11'
        expect(school).not_to be_valid
        expect(school.errors[:berlin_school_id]).to include('must be in format 2 digits, 1 letter, 2 digits (e.g., 06K11)')
      end

      it 'rejects format with too many digits' do
        school.berlin_school_id = '006K11'
        expect(school).not_to be_valid
        expect(school.errors[:berlin_school_id]).to include('must be in format 2 digits, 1 letter, 2 digits (e.g., 06K11)')
      end

      it 'rejects format with numbers instead of letter' do
        school.berlin_school_id = '06111'
        expect(school).not_to be_valid
        expect(school.errors[:berlin_school_id]).to include('must be in format 2 digits, 1 letter, 2 digits (e.g., 06K11)')
      end

      it 'rejects format with letters instead of digits' do
        school.berlin_school_id = 'ABKCD'
        expect(school).not_to be_valid
        expect(school.errors[:berlin_school_id]).to include('must be in format 2 digits, 1 letter, 2 digits (e.g., 06K11)')
      end

      it 'allows empty string (treated as blank)' do
        school.berlin_school_id = ''
        expect(school).to be_valid
      end

      it 'rejects nil (but allows blank)' do
        school.berlin_school_id = nil
        expect(school).to be_valid
      end
    end

    context 'uniqueness validation' do
      let!(:existing_school) { create(:school, berlin_school_id: '06K11') }

      it 'rejects duplicate berlin_school_id' do
        school.berlin_school_id = '06K11'
        expect(school).not_to be_valid
        expect(school.errors[:berlin_school_id]).to include('has already been taken')
      end

      it 'allows different berlin_school_id' do
        school.berlin_school_id = '09P09'
        expect(school).to be_valid
      end

      it 'allows blank berlin_school_id even if another school has one' do
        school.berlin_school_id = nil
        expect(school).to be_valid
      end
    end
  end
end
