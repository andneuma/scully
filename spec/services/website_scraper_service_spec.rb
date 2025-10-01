require 'rails_helper'

RSpec.describe WebsiteScraperService do
  let(:school) { create(:school, website: 'https://example.com') }
  let(:service) { described_class.new(school) }

  describe '#scrape_and_check' do
    let(:html_content) do
      <<~HTML
        <!DOCTYPE html>
        <html>
          <head><title>School Website</title></head>
          <body>
            <h1>Welcome to Our School</h1>
            <p>We invite you to our Tag der offenen Tür on March 15th.</p>
            <p>Also join us for our Informationstag on April 20th.</p>
            <script>console.log('test');</script>
          </body>
        </html>
      HTML
    end

    context 'when website returns successful response' do
      before do
        stub_request(:get, school.website)
          .to_return(status: 200, body: html_content, headers: { 'Content-Type' => 'text/html' })
      end

      it 'finds matching phrases' do
        found_phrases = service.scrape_and_check
        expect(found_phrases).to include('Tag der offenen Tür')
        expect(found_phrases).to include('Informationstag')
      end

      it 'creates match records for found phrases' do
        expect {
          service.scrape_and_check
        }.to change { school.matches.count }.by(2)
      end

      it 'updates the school last_checked timestamp' do
        expect {
          service.scrape_and_check
        }.to change { school.reload.last_checked }
      end

      it 'sets the match url to school website' do
        service.scrape_and_check
        match = school.matches.last
        expect(match.url).to eq(school.website)
      end

      it 'sets notified to false for new matches' do
        service.scrape_and_check
        match = school.matches.last
        expect(match.notified).to be false
      end
    end

    context 'when phrase already exists recently' do
      before do
        stub_request(:get, school.website)
          .to_return(status: 200, body: html_content, headers: { 'Content-Type' => 'text/html' })
        
        create(:match, 
          school: school, 
          phrase: 'Tag der offenen Tür',
          found_at: 10.days.ago
        )
      end

      it 'does not create duplicate matches' do
        expect {
          service.scrape_and_check
        }.to change { school.matches.count }.by(1) # Only Informationstag
      end
    end

    context 'when website has no matching phrases' do
      let(:html_without_matches) do
        <<~HTML
          <!DOCTYPE html>
          <html>
            <body><h1>Normal School Content</h1></body>
          </html>
        HTML
      end

      before do
        stub_request(:get, school.website)
          .to_return(status: 200, body: html_without_matches, headers: { 'Content-Type' => 'text/html' })
      end

      it 'does not create any matches' do
        expect {
          service.scrape_and_check
        }.not_to change { school.matches.count }
      end

      it 'returns an empty array' do
        result = service.scrape_and_check
        expect(result).to eq([])
      end

      it 'still updates last_checked' do
        expect {
          service.scrape_and_check
        }.to change { school.reload.last_checked }
      end
    end

    context 'when website returns an error' do
      before do
        stub_request(:get, school.website)
          .to_return(status: 404)
      end

      it 'does not create any matches' do
        expect {
          service.scrape_and_check
        }.not_to change { school.matches.count }
      end

      it 'returns an empty array' do
        result = service.scrape_and_check
        expect(result).to eq([])
      end

      it 'still updates last_checked' do
        expect {
          service.scrape_and_check
        }.to change { school.reload.last_checked }
      end
    end

    context 'when request times out' do
      before do
        stub_request(:get, school.website).to_timeout
      end

      it 'handles the error gracefully' do
        expect {
          service.scrape_and_check
        }.not_to raise_error
      end

      it 'returns an empty array' do
        result = service.scrape_and_check
        expect(result).to eq([])
      end

      it 'still updates last_checked' do
        expect {
          service.scrape_and_check
        }.to change { school.reload.last_checked }
      end
    end

    context 'when school has no website' do
      let(:school_without_website) { build(:school, :without_website) }
      let(:service) { described_class.new(school_without_website) }

      it 'returns nil without making requests' do
        result = service.scrape_and_check
        expect(result).to be_nil
      end
    end
  end

  describe '.scrape_all_schools' do
    let!(:school1) { create(:school, website: 'https://school1.com') }
    let!(:school2) { create(:school, website: 'https://school2.com') }
    
    let(:html_with_match) do
      '<html><body>Tag der offenen Tür</body></html>'
    end

    before do
      stub_request(:get, school1.website)
        .to_return(status: 200, body: html_with_match, headers: { 'Content-Type' => 'text/html' })
      stub_request(:get, school2.website)
        .to_return(status: 200, body: html_with_match, headers: { 'Content-Type' => 'text/html' })
      
      allow_any_instance_of(Object).to receive(:sleep)
    end

    it 'scrapes all schools' do
      described_class.scrape_all_schools
      expect(school1.reload.last_checked).not_to be_nil
      expect(school2.reload.last_checked).not_to be_nil
    end

    it 'creates matches for all schools' do
      expect {
        described_class.scrape_all_schools
      }.to change { Match.count }.by(2)
    end
  end

  describe 'TARGET_PHRASES' do
    it 'includes all expected German phrases' do
      expected_phrases = [
        "Tag der offenen Tür",
        "Tage der offenen Tür", 
        "Tag der offenen Türe",
        "Tage der offenen Türe",
        "Offene Tür",
        "Offene Türe",
        "Schulbesichtigung",
        "Informationsveranstaltung",
        "Elterninfo",
        "Schulinfo",
        "Besichtigung",
        "Schulführung",
        "Informationstag",
        "Informationsabend",
        "Schnuppertag",
        "Kennenlernabend"
      ]
      
      expect(WebsiteScraperService::TARGET_PHRASES).to match_array(expected_phrases)
    end
  end
end


