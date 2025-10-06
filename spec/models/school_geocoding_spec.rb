require 'rails_helper'

RSpec.describe School, 'geocoding functionality' do
  describe '#coordinates_present?' do
    it 'returns true when both coordinates are present' do
      school = School.new(latitude: 52.5169271, longitude: 13.4950339)
      expect(school.coordinates_present?).to be true
    end

    it 'returns false when only latitude is present' do
      school = School.new(latitude: 52.5169271, longitude: nil)
      expect(school.coordinates_present?).to be false
    end

    it 'returns false when only longitude is present' do
      school = School.new(latitude: nil, longitude: 13.4950339)
      expect(school.coordinates_present?).to be false
    end

    it 'returns false when both are nil' do
      school = School.new(latitude: nil, longitude: nil)
      expect(school.coordinates_present?).to be false
    end
  end

  describe '#coordinates' do
    it 'returns hash when coordinates are present' do
      school = School.new(latitude: 52.5169271, longitude: 13.4950339)
      
      expect(school.coordinates[:latitude]).to be_within(0.0001).of(52.5169271)
      expect(school.coordinates[:longitude]).to be_within(0.0001).of(13.4950339)
    end

    it 'returns nil when coordinates are not present' do
      school = School.new(latitude: nil, longitude: nil)
      expect(school.coordinates).to be_nil
    end
  end

  describe 'coordinate validations' do
    it 'validates latitude range' do
      school = School.new(latitude: 91, longitude: 0)
      expect(school).not_to be_valid
      expect(school.errors[:latitude]).to include('must be less than or equal to 90')
    end

    it 'validates longitude range' do
      school = School.new(latitude: 0, longitude: 181)
      expect(school).not_to be_valid
      expect(school.errors[:longitude]).to include('must be less than or equal to 90')
    end

    it 'allows valid coordinates' do
      school = School.new(name: 'Test School', school_website: 'https://example.com', address: 'Test Address', latitude: 52.5169271, longitude: 13.4950339)
      expect(school).to be_valid
    end
  end

  describe '#geocode_address' do
    let(:school) { School.new(name: 'Test School', school_website: 'https://example.com', address: 'Test Address') }
    let(:mock_result) { { latitude: 52.5169271, longitude: 13.4950339, display_name: 'Test Location' } }

    it 'updates coordinates when geocoding succeeds' do
      allow(GeocoderService).to receive(:geocode).and_return(mock_result)
      school.save!
      
      school.geocode_address
      school.reload
      
      expect(school.latitude).to be_within(0.0001).of(52.5169271)
      expect(school.longitude).to be_within(0.0001).of(13.4950339)
    end

    it 'does not update coordinates when geocoding fails' do
      allow(GeocoderService).to receive(:geocode).and_return(nil)
      original_lat = school.latitude
      original_lon = school.longitude
      
      school.geocode_address
      
      expect(school.latitude).to eq(original_lat)
      expect(school.longitude).to eq(original_lon)
    end

    it 'does not attempt geocoding when address is blank' do
      school.address = ''
      allow(GeocoderService).to receive(:geocode)
      
      school.geocode_address
      
      expect(GeocoderService).not_to have_received(:geocode)
    end
  end
end