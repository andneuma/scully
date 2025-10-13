require 'rails_helper'

RSpec.describe School, type: :model do
  describe '#formatted_address' do
    context 'when all address components are present' do
      let(:school) { build(:school, street: 'Musterstraße 123', postal_code: '10115', city: 'Berlin') }

      it 'returns complete formatted address' do
        expect(school.formatted_address_from_components).to eq('Musterstraße 123, 10115 Berlin')
      end
    end

    context 'when street is missing' do
      let(:school) { build(:school, street: nil, postal_code: '10115', city: 'Berlin') }

      it 'returns postal code and city only' do
        expect(school.formatted_address_from_components).to eq('10115 Berlin')
      end
    end

    context 'when postal_code is missing' do
      let(:school) { build(:school, street: 'Musterstraße 123', postal_code: nil, city: 'Berlin') }

      it 'returns street and city only' do
        expect(school.formatted_address_from_components).to eq('Musterstraße 123, Berlin')
      end
    end

    context 'when city is missing' do
      let(:school) { build(:school, street: 'Musterstraße 123', postal_code: '10115', city: nil) }

      it 'returns street and postal code only' do
        expect(school.formatted_address_from_components).to eq('Musterstraße 123, 10115')
      end
    end

    context 'when only street is present' do
      let(:school) { build(:school, street: 'Musterstraße 123', postal_code: nil, city: nil) }

      it 'returns street only' do
        expect(school.formatted_address_from_components).to eq('Musterstraße 123')
      end
    end

    context 'when only postal_code and city are present' do
      let(:school) { build(:school, street: nil, postal_code: '10115', city: 'Berlin') }

      it 'returns postal code and city' do
        expect(school.formatted_address_from_components).to eq('10115 Berlin')
      end
    end

    context 'when all components are missing' do
      let(:school) { build(:school, street: nil, postal_code: nil, city: nil) }

      it 'returns empty string' do
        expect(school.formatted_address_from_components).to eq('')
      end
    end

    context 'with empty strings' do
      let(:school) { build(:school, street: '', postal_code: '', city: '') }

      it 'returns empty string' do
        expect(school.formatted_address_from_components).to eq('')
      end
    end
  end
end
