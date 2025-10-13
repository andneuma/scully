require 'rails_helper'

RSpec.describe Importers::BerlinSchoolsLowEffort::Scrapers::BildungBerlinScraper do
  let(:scraper) { described_class.new }
  
  describe '#extract_school_year_from_caption' do
    it 'extracts school year from caption' do
      result = scraper.send(:extract_school_year_from_caption, 'Schülerschaft 2024/25')
      expect(result).to eq('24/25')
    end
    
    it 'returns nil for caption without year' do
      result = scraper.send(:extract_school_year_from_caption, 'Schülerschaft')
      expect(result).to be_nil
    end
    
    it 'returns nil for blank caption' do
      result = scraper.send(:extract_school_year_from_caption, '')
      expect(result).to be_nil
    end
  end
  
  describe '#scrape_by_school_id' do
    context 'with invalid school ID' do
      it 'returns empty hash for blank school ID' do
        result = scraper.scrape_by_school_id('')
        expect(result).to eq({})
      end
      
      it 'returns empty hash for nil school ID' do
        result = scraper.scrape_by_school_id(nil)
        expect(result).to eq({})
      end
    end
  end
end