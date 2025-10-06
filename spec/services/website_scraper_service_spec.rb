require 'rails_helper'

RSpec.describe WebsiteScraperService do
  let(:school) { create(:school, school_website: 'https://example.com') }

  describe '.scrape_and_extract_dom_snippets' do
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
        stub_request(:get, school.school_website)
          .to_return(status: 200, body: html_content, headers: { 'Content-Type' => 'text/html' })
      end

      it 'finds matching phrases and returns DOM snippets' do
        dom_snippets = described_class.scrape_and_extract_dom_snippets(school.school_website)
        expect(dom_snippets).to be_an(Array)
        expect(dom_snippets).not_to be_empty
        expect(dom_snippets.first).to include('Tag der offenen Tür')
        # Check that at least one snippet contains Informationstag
        expect(dom_snippets.any? { |snippet| snippet.include?('Informationstag') }).to be true
      end

      it 'returns DOM snippets containing relevant content' do
        dom_snippets = described_class.scrape_and_extract_dom_snippets(school.school_website)
        expect(dom_snippets).to be_an(Array)
        expect(dom_snippets).not_to be_empty
        
        # Check that snippets contain substantial HTML content
        dom_snippets.each do |snippet|
          expect(snippet).to include('<')
          expect(snippet.length).to be > 50
        end
      end
    end

    context 'when phrase already exists recently' do
      before do
        stub_request(:get, school.school_website)
          .to_return(status: 200, body: html_content, headers: { 'Content-Type' => 'text/html' })
        
        create(:match, 
          school: school, 
          phrase: 'Tag der offenen Tür',
          found_at: 10.days.ago
        )
      end

      it 'still returns DOM snippets even with existing matches' do
        dom_snippets = described_class.scrape_and_extract_dom_snippets(school.school_website)
        expect(dom_snippets).to be_an(Array)
        expect(dom_snippets).not_to be_empty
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
        stub_request(:get, school.school_website)
          .to_return(status: 200, body: html_without_matches, headers: { 'Content-Type' => 'text/html' })
      end

      it 'does not create any matches' do
        expect {
          described_class.scrape_and_extract_dom_snippets(school.school_website)
        }.not_to change { school.matches.count }
      end

      it 'returns an empty array' do
        result = described_class.scrape_and_extract_dom_snippets(school.school_website)
        expect(result).to eq([])
      end

    end

    context 'when website returns an error' do
      before do
        stub_request(:get, school.school_website)
          .to_return(status: 404)
      end

      it 'does not create any matches' do
        expect {
          described_class.scrape_and_extract_dom_snippets(school.school_website)
        }.not_to change { school.matches.count }
      end

      it 'returns an empty array' do
        result = described_class.scrape_and_extract_dom_snippets(school.school_website)
        expect(result).to eq([])
      end

    end

    context 'when request times out' do
      before do
        stub_request(:get, school.school_website).to_timeout
      end

      it 'handles the error gracefully' do
        expect {
          described_class.scrape_and_extract_dom_snippets(school.school_website)
        }.not_to raise_error
      end

      it 'returns an empty array' do
        result = described_class.scrape_and_extract_dom_snippets(school.school_website)
        expect(result).to eq([])
      end

    end

    context 'when school has no website' do
      let(:school_without_website) { build(:school, :without_website) }
      let(:service) { described_class.new(school_without_website) }

      it 'returns empty array without making requests' do
        dom_snippets = described_class.scrape_and_extract_dom_snippets(school_without_website.school_website)
        expect(dom_snippets).to be_empty
      end
    end
  end

  describe '.scrape_all_schools' do
    let!(:school1) { create(:school, school_website: 'https://school1.com') }
    let!(:school2) { create(:school, school_website: 'https://school2.com') }
    
    let(:html_with_match) do
      '<html><body><p>We invite you to our Tag der offenen Tür on March 15th.</p></body></html>'
    end

    before do
      stub_request(:get, school1.school_website)
        .to_return(status: 200, body: html_with_match, headers: { 'Content-Type' => 'text/html' })
      stub_request(:get, school2.school_website)
        .to_return(status: 200, body: html_with_match, headers: { 'Content-Type' => 'text/html' })
      
      allow_any_instance_of(Object).to receive(:sleep)
    end

    it 'scrapes all schools' do
      described_class.scrape_all_schools
      # Schools should be processed without errors
    end

    it 'processes all schools and logs results' do
      expect(Rails.logger).to receive(:info).at_least(:once)
      described_class.scrape_all_schools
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
        "Kennenlernabend",
        "Kennenlerntag"
      ]
      
      expect(WebsiteScraperService::TARGET_PHRASES).to match_array(expected_phrases)
    end
  end
end


