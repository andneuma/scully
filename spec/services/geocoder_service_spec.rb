require 'rails_helper'

RSpec.describe GeocoderService do
  describe '.geocode' do
    context 'with invalid addresses' do
      it 'returns nil for blank address' do
        result = GeocoderService.geocode('')
        expect(result).to be_nil
      end

      it 'returns nil for nil address' do
        result = GeocoderService.geocode(nil)
        expect(result).to be_nil
      end
    end

    context 'with network errors' do
      it 'handles network timeouts gracefully' do
        allow(GeocoderService).to receive(:get).and_raise(Timeout::Error)
        
        result = GeocoderService.geocode('Test Address, Berlin')
        expect(result).to be_nil
      end
    end
  end

  describe '.clean_address_for_geocoding' do
    it 'fixes missing spaces between street and postal code' do
      cleaned = GeocoderService.send(:clean_address_for_geocoding, 'Granitzstraße 38 (A)13189 Berlin')
      expect(cleaned).to eq('Granitzstraße 38 (A) 13189 Berlin')
    end

    it 'fixes missing spaces between house number and postal code' do
      cleaned = GeocoderService.send(:clean_address_for_geocoding, 'Guerickestr. 4-610587 Berlin')
      expect(cleaned).to eq('Guerickestr. 4-6 10587 Berlin')
    end

    it 'adds Berlin and Deutschland if missing' do
      cleaned = GeocoderService.send(:clean_address_for_geocoding, 'Test Street 1, 10115')
      expect(cleaned).to eq('Test Street 1, 10115, Berlin, Deutschland')
    end

    it 'normalizes multiple spaces' do
      cleaned = GeocoderService.send(:clean_address_for_geocoding, 'Test   Street   1,   10115   Berlin')
      expect(cleaned).to eq('Test Street 1, 10115 Berlin')
    end
  end

  describe '.geocode_structured' do
    it 'returns nil for addresses without postal code' do
      result = GeocoderService.send(:geocode_structured, 'Mainzer Straße, Berlin')
      expect(result).to be_nil
    end
  end

  describe '.geocode_by_postal_code' do
    it 'returns nil for addresses without postal code' do
      result = GeocoderService.send(:geocode_by_postal_code, 'Some Street, Berlin')
      expect(result).to be_nil
    end
  end

  describe '.reverse_geocode' do
    it 'returns nil for invalid coordinates' do
      result = GeocoderService.reverse_geocode(nil, nil)
      expect(result).to be_nil
    end
  end
end