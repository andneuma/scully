require 'rails_helper'

RSpec.describe Importers::BerlinSchoolsLowEffort::Scrapers::PrivateGymnasiumScraper do
  let(:scraper) { described_class.new }
  
  describe '#scrape' do
    context 'with limit parameter' do
      it 'limits the number of schools scraped' do
        # Mock the HTTP request to return a sample HTML page
        sample_html = <<~HTML
          <html>
            <body>
              <table>
                <tr class="odd">
                  <td></td>
                  <td>
                    <strong><a href="/test-gymnasium">Test Gymnasium</a></strong>
                    Charlottenburg-Wilmersdorf
                  </td>
                </tr>
                <tr class="even">
                  <td></td>
                  <td>
                    <strong><a href="/another-gymnasium">Another Gymnasium</a></strong>
                    Mitte
                  </td>
                </tr>
              </table>
            </body>
          </html>
        HTML
        
        stub_request(:get, "https://www.berliner-privatschulen.de/gymnasien")
          .to_return(status: 200, body: sample_html, headers: {})
        
        # Mock the detail page scraping
        allow(scraper).to receive(:scrape_school_detail).and_return({
          name: 'Test Gymnasium',
          address: 'Test Address, 10115 Berlin',
          district: 'Charlottenburg-Wilmersdorf',
          federal: false,
          school_type: 'Gymnasium',
          berlin_school_id: '01G01'
        })
        
        result = scraper.scrape(limit: 1)
        
        expect(result.length).to eq(1)
        expect(result.first[:name]).to eq('Test Gymnasium')
        expect(result.first[:school_type]).to eq('Gymnasium')
        expect(result.first[:federal]).to be false
      end
    end
  end
  
  describe '#extract_school_links' do
    it 'extracts school links from the gymnasium list page' do
      sample_html = <<~HTML
        <html>
          <body>
            <table>
              <tr class="odd">
                <td></td>
                <td>
                  <strong><a href="/berlin-cosmopolitan-school-gymnasium">Berlin Cosmopolitan School</a></strong>
                  Mitte
                </td>
              </tr>
              <tr class="even">
                <td></td>
                <td>
                  <strong><a href="/canisius-kolleg">Canisius-Kolleg</a></strong>
                  Tiergarten
                </td>
              </tr>
            </table>
          </body>
        </html>
      HTML
      
      stub_request(:get, "https://www.berliner-privatschulen.de/gymnasien")
        .to_return(status: 200, body: sample_html, headers: {})
      
      links = scraper.send(:extract_school_links)
      
      expect(links.length).to eq(2)
      expect(links.first[:name]).to eq('Berlin Cosmopolitan School')
      expect(links.first[:district]).to eq('Mitte')
      expect(links.first[:federal]).to be false
      expect(links.first[:school_type]).to eq('Gymnasium')
      expect(links.first[:detail_url]).to include('berliner-privatschulen.de')
    end
  end
  
  describe '#extract_berlin_school_id' do
    it 'extracts berlin school id from school detail page' do
      sample_html = <<~HTML
        <html>
          <body>
            <div class="field-name-field-schulnummer">
              <div class="field-item">01G01</div>
            </div>
          </body>
        </html>
      HTML
      
      doc = Nokogiri::HTML(sample_html)
      school_id = scraper.send(:extract_berlin_school_id, doc)
      
      expect(school_id).to eq('01G01')
    end
    
    it 'returns nil for invalid school id format' do
      sample_html = <<~HTML
        <html>
          <body>
            <div class="field-name-field-schulnummer">
              <div class="field-item">invalid-id</div>
            </div>
          </body>
        </html>
      HTML
      
      doc = Nokogiri::HTML(sample_html)
      school_id = scraper.send(:extract_berlin_school_id, doc)
      
      expect(school_id).to be_nil
    end
  end
  
  describe '#extract_contact_info' do
    it 'extracts email and phone from school detail page' do
      sample_html = <<~HTML
        <html>
          <body>
            <a href="mailto:info@test-gymnasium.de">info@test-gymnasium.de</a>
            <p>Tel: +49 30 12345678</p>
          </body>
        </html>
      HTML
      
      doc = Nokogiri::HTML(sample_html)
      contact_info = scraper.send(:extract_contact_info, doc)
      
      expect(contact_info[:email]).to eq('info@test-gymnasium.de')
      expect(contact_info[:phone]).to eq('+49 30 12345678')
    end
  end
end
