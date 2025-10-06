require 'rails_helper'

RSpec.describe OpenHouseDateExtractor do
  let(:school) { create(:school, school_website: 'https://example.com') }

  describe '.extract_date' do
    context 'when URL is invalid' do
      it 'returns nil for non-HTTPS URLs' do
        result = described_class.extract_date('http://example.com')
        expect(result).to be_nil
      end

      it 'returns nil for malformed URLs' do
        result = described_class.extract_date('not-a-url')
        expect(result).to be_nil
      end

      it 'returns nil for URLs without domain' do
        result = described_class.extract_date('https://')
        expect(result).to be_nil
      end

      it 'returns nil for URLs with invalid domain format' do
        result = described_class.extract_date('https://invalid')
        expect(result).to be_nil
      end

      it 'returns nil for empty URL' do
        result = described_class.extract_date('')
        expect(result).to be_nil
      end

      it 'returns nil for nil URL' do
        result = described_class.extract_date(nil)
        expect(result).to be_nil
      end
    end

    context 'when website has open house information' do
      let(:html_content) do
        <<~HTML
          <!DOCTYPE html>
          <html>
            <head><title>School Website</title></head>
            <body>
              <h1>Welcome to Our School</h1>
              <p>We invite you to our Tag der offenen Tür on March 15th, 2025.</p>
              <p>Also join us for our Informationstag on April 20th, 2025.</p>
            </body>
          </html>
        HTML
      end

      before do
        stub_request(:get, school.school_website)
          .to_return(status: 200, body: html_content, headers: { 'Content-Type' => 'text/html' })
        
        # Mock AI service to return a valid date
        allow(AiService).to receive(:extract_open_house_dates).and_return('15.03.2025')
      end

      it 'extracts the open house date' do
        date = described_class.extract_date(school.school_website)
        expect(date).to eq('15.03.2025')
      end

      it 'calls WebsiteScraperService with the correct URL' do
        expect(WebsiteScraperService).to receive(:scrape_and_extract_dom_snippets)
          .with(school.school_website)
          .and_return(['<p>Tag der offenen Tür on March 15th, 2025</p>'])
        
        described_class.extract_date(school.school_website)
      end

      it 'calls AiService with DOM snippets' do
        dom_snippets = ['<p>Tag der offenen Tür on March 15th, 2025</p>']
        allow(WebsiteScraperService).to receive(:scrape_and_extract_dom_snippets)
          .and_return(dom_snippets)
        
        expect(AiService).to receive(:extract_open_house_dates)
          .with(dom_snippets)
          .and_return('15.03.2025')
        
        described_class.extract_date(school.school_website)
      end
    end

    context 'when website has no open house information' do
      let(:html_content) do
        <<~HTML
          <!DOCTYPE html>
          <html>
            <head><title>School Website</title></head>
            <body>
              <h1>Welcome to Our School</h1>
              <p>We are a great school with excellent programs.</p>
            </body>
          </html>
        HTML
      end

      before do
        stub_request(:get, school.school_website)
          .to_return(status: 200, body: html_content, headers: { 'Content-Type' => 'text/html' })
      end

      it 'returns nil when no keywords found' do
        date = described_class.extract_date(school.school_website)
        expect(date).to be_nil
      end

      it 'does not call AiService when no snippets found' do
        expect(AiService).not_to receive(:extract_open_house_dates)
        described_class.extract_date(school.school_website)
      end
    end

    context 'when AI service returns NO_DATE' do
      let(:html_content) do
        <<~HTML
          <!DOCTYPE html>
          <html>
            <body>
              <p>Tag der offenen Tür - more information coming soon</p>
            </body>
          </html>
        HTML
      end

      before do
        stub_request(:get, school.school_website)
          .to_return(status: 200, body: html_content, headers: { 'Content-Type' => 'text/html' })
        
        allow(AiService).to receive(:extract_open_house_dates).and_return('NO_DATE')
      end

      it 'returns nil when AI cannot extract date' do
        date = described_class.extract_date(school.school_website)
        expect(date).to be_nil
      end
    end

    context 'when AI service returns blank response' do
      let(:html_content) do
        <<~HTML
          <!DOCTYPE html>
          <html>
            <body>
              <p>Tag der offenen Tür - more information coming soon</p>
            </body>
          </html>
        HTML
      end

      before do
        stub_request(:get, school.school_website)
          .to_return(status: 200, body: html_content, headers: { 'Content-Type' => 'text/html' })
        
        allow(AiService).to receive(:extract_open_house_dates).and_return('')
      end

      it 'returns nil when AI returns blank' do
        date = described_class.extract_date(school.school_website)
        expect(date).to be_nil
      end
    end

    context 'when website URL is blank' do
      it 'returns nil for blank URL' do
        date = described_class.extract_date('')
        expect(date).to be_nil
      end

      it 'returns nil for nil URL' do
        date = described_class.extract_date(nil)
        expect(date).to be_nil
      end
    end

    context 'when website returns an error' do
      before do
        stub_request(:get, school.school_website)
          .to_return(status: 404)
      end

      it 'returns nil when website is not accessible' do
        date = described_class.extract_date(school.school_website)
        expect(date).to be_nil
      end
    end

    context 'when an exception occurs' do
      before do
        allow(WebsiteScraperService).to receive(:scrape_and_extract_dom_snippets)
          .and_raise(StandardError, 'Network error')
      end

      it 'returns nil and logs the error' do
        expect(Rails.logger).to receive(:error).with(/OpenHouseDateExtractor error/)
        date = described_class.extract_date(school.school_website)
        expect(date).to be_nil
      end
    end
  end

  describe '.test_extraction' do
    let(:html_content) do
      <<~HTML
        <!DOCTYPE html>
        <html>
          <body>
            <p>Tag der offenen Tür on March 15th, 2025</p>
          </body>
        </html>
      HTML
    end

    before do
      stub_request(:get, school.school_website)
        .to_return(status: 200, body: html_content, headers: { 'Content-Type' => 'text/html' })
      
      # Stub the geocoding API to prevent interference
      stub_request(:get, /nominatim\.openstreetmap\.org/)
        .to_return(
          status: 200,
          body: [{
            'lat' => '52.5169271',
            'lon' => '13.4950339',
            'display_name' => 'Test Address, Berlin, Deutschland',
            'address' => {
              'postcode' => '10115',
              'suburb' => 'Mitte',
              'house_number' => '1',
              'road' => 'Unter den Linden',
              'city' => 'Berlin',
              'country' => 'Deutschland'
            }
          }].to_json,
          headers: { 'Content-Type' => 'application/json' }
        )
      
      allow(AiService).to receive(:extract_open_house_dates).and_return('15.03.2025')
    end

    it 'returns success result when date is found' do
      allow(WebsiteScraperService).to receive(:scrape_and_extract_dom_snippets)
        .and_return(['<p>Tag der offenen Tür on March 15th, 2025</p>'])
      
      result = described_class.test_extraction(school.school_website)
      
      expect(result[:found]).to be true
      expect(result[:date]).to eq('15.03.2025')
    end

    it 'returns failure result when no keywords found' do
      allow(WebsiteScraperService).to receive(:scrape_and_extract_dom_snippets)
        .and_return([])
      
      result = described_class.test_extraction(school.school_website)
      
      expect(result[:found]).to be false
      expect(result[:reason]).to eq('No keywords found')
    end

    it 'returns failure result when AI extraction fails' do
      allow(WebsiteScraperService).to receive(:scrape_and_extract_dom_snippets)
        .and_return(['<p>Tag der offenen Tür on March 15th, 2025</p>'])
      allow(AiService).to receive(:extract_open_house_dates).and_return('NO_DATE')
      
      result = described_class.test_extraction(school.school_website)
      
      expect(result[:found]).to be false
      expect(result[:reason]).to eq('AI extraction failed')
      expect(result[:ai_response]).to eq('NO_DATE')
    end
  end
end
