require 'rails_helper'

RSpec.describe Importers::BerlinSchoolsLowEffort::Scrapers::PrivateGemeinschaftsschulenScraper do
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
                    <strong><a href="/test-gemeinschaftsschule">Test Gemeinschaftsschule</a></strong>
                    Charlottenburg-Wilmersdorf
                  </td>
                </tr>
                <tr class="even">
                  <td></td>
                  <td>
                    <strong><a href="/another-gemeinschaftsschule">Another Gemeinschaftsschule</a></strong>
                    Mitte
                  </td>
                </tr>
              </table>
            </body>
          </html>
        HTML
        
        stub_request(:get, "https://www.berliner-privatschulen.de/gemeinschaftsschulen")
          .to_return(status: 200, body: sample_html, headers: {})
        
        # Mock the detail page scraping
        allow(scraper).to receive(:scrape_school_detail).and_return({
          name: 'Test Gemeinschaftsschule',
          address: 'Test Address, 10115 Berlin',
          district: 'Charlottenburg-Wilmersdorf',
          federal: false,
          school_type: 'Gemeinschaftsschule',
          berlin_school_id: '01G01'
        })
        
        result = scraper.scrape(limit: 1)
        
        expect(result.length).to eq(1)
        expect(result.first[:name]).to eq('Test Gemeinschaftsschule')
        expect(result.first[:school_type]).to eq('Gemeinschaftsschule')
        expect(result.first[:federal]).to be false
      end
    end
  end
  
  describe '#extract_school_links' do
    it 'extracts school links from the gemeinschaftsschulen list page' do
      sample_html = <<~HTML
        <html>
          <body>
            <table>
              <tr class="odd">
                <td></td>
                <td>
                  <strong><a href="/alternativschule-berlin">Alternativschule Berlin</a></strong>
                  Waidmannslust
                </td>
              </tr>
              <tr class="even">
                <td></td>
                <td>
                  <strong><a href="/annie-heuser-schule">Annie-Heuser-Schule</a></strong>
                  Wilmersdorf
                </td>
              </tr>
            </table>
          </body>
        </html>
      HTML
      
      stub_request(:get, "https://www.berliner-privatschulen.de/gemeinschaftsschulen")
        .to_return(status: 200, body: sample_html, headers: {})
      
      links = scraper.send(:extract_school_links)
      
      expect(links.length).to eq(2)
      expect(links.first[:name]).to eq('Alternativschule Berlin')
      expect(links.first[:district]).to eq('Waidmannslust')
      expect(links.first[:federal]).to be false
      expect(links.first[:school_type]).to eq('Gemeinschaftsschule')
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
            <a href="mailto:info@test-gemeinschaftsschule.de">info@test-gemeinschaftsschule.de</a>
            <p>Tel: +49 30 12345678</p>
          </body>
        </html>
      HTML
      
      doc = Nokogiri::HTML(sample_html)
      contact_info = scraper.send(:extract_contact_info, doc)
      
      expect(contact_info[:email]).to eq('info@test-gemeinschaftsschule.de')
      expect(contact_info[:phone]).to eq('+49 30 12345678')
    end
  end
end
