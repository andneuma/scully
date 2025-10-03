require 'rails_helper'

RSpec.describe GeocoderService do
  before(:all) do
    # Disable the global WebMock stub that interferes with these tests
    WebMock.reset!
  end
  describe '.geocode' do
    let(:valid_address) { 'Atzpodienstraße 19, 10365 Berlin, Deutschland' }
    let(:mock_response) do
      {
        latitude: 52.5169271,
        longitude: 13.4950339,
        address: "Schule auf dem lichten Berg, 19, Atzpodienstraße, Bornitz-Viertel, Lichtenberg, Berlin, 10365, Deutschland",
        display_name: "Schule auf dem lichten Berg, 19, Atzpodienstraße, Bornitz-Viertel, Lichtenberg, Berlin, 10365, Deutschland",
        postal_code: "10365",
        district: "Lichtenberg",
        street: "19 Atzpodienstraße",
        city: "Berlin",
        country: "Deutschland"
      }
    end

    context 'with a valid address' do
      before do
        stub_request(:get, "https://nominatim.openstreetmap.org/search")
          .with(
            query: {
              q: valid_address,
              format: 'json',
              limit: 1,
              addressdetails: 1
            },
            headers: {
              'User-Agent' => 'SchoolTracker/1.0'
            }
          )
          .to_return(
            status: 200,
            body: [
              {
                'lat' => '52.5169271',
                'lon' => '13.4950339',
                'display_name' => 'Schule auf dem lichten Berg, 19, Atzpodienstraße, Bornitz-Viertel, Lichtenberg, Berlin, 10365, Deutschland',
                'address' => {
                  'postcode' => '10365',
                  'suburb' => 'Lichtenberg',
                  'house_number' => '19',
                  'road' => 'Atzpodienstraße',
                  'city' => 'Berlin',
                  'country' => 'Deutschland'
                }
              }
            ].to_json,
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it 'returns coordinates and detailed geodata' do
        result = described_class.geocode(valid_address)
        
        expect(result).to eq(mock_response)
        expect(result[:latitude]).to eq(52.5169271)
        expect(result[:longitude]).to eq(13.4950339)
        expect(result[:display_name]).to include('Schule auf dem lichten Berg')
        expect(result[:postal_code]).to eq('10365')
        expect(result[:district]).to eq('Lichtenberg')
        expect(result[:street]).to eq('19 Atzpodienstraße')
        expect(result[:city]).to eq('Berlin')
        expect(result[:country]).to eq('Deutschland')
      end
    end

    context 'with an invalid address' do
      before do
        stub_request(:get, "https://nominatim.openstreetmap.org/search")
          .with(
            query: {
              q: 'Invalid Address 12345',
              format: 'json',
              limit: 1,
              addressdetails: 1
            },
            headers: {
              'User-Agent' => 'SchoolTracker/1.0'
            }
          )
          .to_return(
            status: 200,
            body: [].to_json,
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it 'returns nil for invalid address' do
        result = described_class.geocode('Invalid Address 12345')
        expect(result).to be_nil
      end
    end

    context 'with blank address' do
      it 'returns nil for blank address' do
        expect(described_class.geocode('')).to be_nil
        expect(described_class.geocode(nil)).to be_nil
      end
    end

    context 'when API request fails' do
      before do
        stub_request(:get, "https://nominatim.openstreetmap.org/search")
          .with(
            query: {
              q: valid_address,
              format: 'json',
              limit: 1,
              addressdetails: 1
            },
            headers: {
              'User-Agent' => 'SchoolTracker/1.0'
            }
          )
          .to_return(status: 500, body: 'Internal Server Error')
      end

      it 'returns nil for failed request' do
        result = described_class.geocode(valid_address)
        expect(result).to be_nil
      end
    end

    context 'when API returns invalid response' do
      before do
        stub_request(:get, "https://nominatim.openstreetmap.org/search")
          .with(
            query: {
              q: valid_address,
              format: 'json',
              limit: 1,
              addressdetails: 1
            },
            headers: {
              'User-Agent' => 'SchoolTracker/1.0'
            }
          )
          .to_return(
            status: 200,
            body: 'invalid json',
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it 'returns nil and logs error' do
        expect(Rails.logger).to receive(:error).with(/Geocoding failed/)
        result = described_class.geocode(valid_address)
        expect(result).to be_nil
      end
    end
  end

  describe '.reverse_geocode' do
    let(:latitude) { 52.5169271 }
    let(:longitude) { 13.4950339 }
    let(:mock_response) do
      {
        address: "Schule auf dem lichten Berg, 19, Atzpodienstraße, Bornitz-Viertel, Lichtenberg, Berlin, 10365, Deutschland",
        latitude: 52.5169271,
        longitude: 13.4950339
      }
    end

    context 'with valid coordinates' do
      before do
        stub_request(:get, "https://nominatim.openstreetmap.org/reverse")
          .with(
            query: {
              lat: latitude,
              lon: longitude,
              format: 'json',
              addressdetails: 1
            },
            headers: {
              'User-Agent' => 'SchoolTracker/1.0'
            }
          )
          .to_return(
            status: 200,
            body: {
              'lat' => '52.5169271',
              'lon' => '13.4950339',
              'display_name' => 'Schule auf dem lichten Berg, 19, Atzpodienstraße, Bornitz-Viertel, Lichtenberg, Berlin, 10365, Deutschland'
            }.to_json,
            headers: { 'Content-Type' => 'application/json' }
          )
      end

      it 'returns address and coordinates' do
        result = described_class.reverse_geocode(latitude, longitude)
        
        expect(result).to eq(mock_response)
        expect(result[:address]).to include('Schule auf dem lichten Berg')
        expect(result[:latitude]).to eq(52.5169271)
        expect(result[:longitude]).to eq(13.4950339)
      end
    end

    context 'with blank coordinates' do
      it 'returns nil for blank coordinates' do
        expect(described_class.reverse_geocode('', '')).to be_nil
        expect(described_class.reverse_geocode(nil, nil)).to be_nil
        expect(described_class.reverse_geocode(latitude, '')).to be_nil
        expect(described_class.reverse_geocode('', longitude)).to be_nil
      end
    end

    context 'when API request fails' do
      before do
        stub_request(:get, "https://nominatim.openstreetmap.org/reverse")
          .with(
            query: {
              lat: latitude,
              lon: longitude,
              format: 'json',
              addressdetails: 1
            },
            headers: {
              'User-Agent' => 'SchoolTracker/1.0'
            }
          )
          .to_return(status: 500, body: 'Internal Server Error')
      end

      it 'returns nil for failed request' do
        result = described_class.reverse_geocode(latitude, longitude)
        expect(result).to be_nil
      end
    end
  end
end
