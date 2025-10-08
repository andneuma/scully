require 'rails_helper'

RSpec.describe School, '#fetch_open_house_date' do
  let(:school) { create(:school, school_website: 'https://example-school.com') }

  before do
    # Mock the OpenHouseDateExtractor service
    allow(OpenHouseDateExtractor).to receive(:extract_date).and_return(nil)
  end

  describe 'when school has no website' do
    it 'returns nil when both websites are blank' do
      allow(school).to receive(:school_website).and_return(nil)
      allow(school).to receive(:school_base_data_website).and_return(nil)
      expect(school.fetch_open_house_date).to be_nil
    end

    it 'returns nil for blank websites' do
      allow(school).to receive(:school_website).and_return('')
      allow(school).to receive(:school_base_data_website).and_return('')
      expect(school.fetch_open_house_date).to be_nil
    end
  end

  describe 'when OpenHouseDateExtractor returns a date' do
    context 'with string date format' do
      before do
        allow(OpenHouseDateExtractor).to receive(:extract_date)
          .with('https://example-school.com')
          .and_return('2025-03-15')
      end

      it 'updates the school with the new date when no existing date' do
        expect(school.fetch_open_house_date).to eq(Date.parse('2025-03-15'))
        expect(school.reload.open_school_date).to eq('2025-03-15')
      end

      it 'updates the school with a newer date' do
        school.update!(open_school_date: '2025-02-01')
        
        expect(school.fetch_open_house_date).to eq(Date.parse('2025-03-15'))
        expect(school.reload.open_school_date).to eq('2025-03-15')
      end

      it 'does not update with an older date' do
        school.update!(open_school_date: '2025-04-01')
        
        expect(school.fetch_open_house_date).to be_nil
        expect(school.reload.open_school_date).to eq('2025-04-01')
      end
    end

    context 'with Date object format' do
      before do
        allow(OpenHouseDateExtractor).to receive(:extract_date)
          .with('https://example-school.com')
          .and_return(Date.parse('2025-03-15'))
      end

      it 'updates the school with the new date' do
        expect(school.fetch_open_house_date).to eq(Date.parse('2025-03-15'))
        expect(school.reload.open_school_date).to eq('2025-03-15')
      end
    end
  end

  describe 'when OpenHouseDateExtractor returns no date' do
    before do
      allow(OpenHouseDateExtractor).to receive(:extract_date)
        .with('https://example-school.com')
        .and_return(nil)
    end

    it 'returns nil and does not update the school' do
      original_date = school.open_school_date
      expect(school.fetch_open_house_date).to be_nil
      expect(school.reload.open_school_date).to eq(original_date)
    end
  end

  describe 'fallback to school_base_data_website' do
    let(:school) { create(:school, school_base_data_website: 'https://base-data-site.com') }

    it 'tries base data website when main website is nil' do
      allow(school).to receive(:school_website).and_return(nil)
      allow(school).to receive(:school_base_data_website).and_return('https://base-data-site.com')
      
      expect(OpenHouseDateExtractor).to receive(:extract_date)
        .with('https://base-data-site.com')
        .and_return('2025-03-15')

      expect(school.fetch_open_house_date).to eq(Date.parse('2025-03-15'))
      expect(school.reload.open_school_date).to eq('2025-03-15')
    end

    it 'tries base data website when main website returns no date' do
      allow(school).to receive(:school_website).and_return('https://main-site.com')
      allow(school).to receive(:school_base_data_website).and_return('https://base-data-site.com')
      
      allow(OpenHouseDateExtractor).to receive(:extract_date)
        .with('https://main-site.com')
        .and_return(nil)
      allow(OpenHouseDateExtractor).to receive(:extract_date)
        .with('https://base-data-site.com')
        .and_return('2025-03-15')

      expect(school.fetch_open_house_date).to eq(Date.parse('2025-03-15'))
      expect(school.reload.open_school_date).to eq('2025-03-15')
    end

    it 'prefers main website over base data website' do
      allow(school).to receive(:school_website).and_return('https://main-site.com')
      allow(school).to receive(:school_base_data_website).and_return('https://base-data-site.com')
      
      allow(OpenHouseDateExtractor).to receive(:extract_date)
        .with('https://main-site.com')
        .and_return('2025-02-15')
      allow(OpenHouseDateExtractor).to receive(:extract_date)
        .with('https://base-data-site.com')
        .and_return('2025-03-15')

      expect(school.fetch_open_house_date).to eq(Date.parse('2025-02-15'))
      expect(school.reload.open_school_date).to eq('2025-02-15')
    end
  end

  describe 'when OpenHouseDateExtractor raises an error' do
    before do
      allow(OpenHouseDateExtractor).to receive(:extract_date)
        .with('https://example-school.com')
        .and_raise(StandardError, 'Network error')
    end

    it 'logs the error and returns nil' do
      expect(Rails.logger).to receive(:error).with(/Failed to fetch open house date for #{school.name}: Network error/)
      expect(school.fetch_open_house_date).to be_nil
    end
  end

  describe 'when date parsing fails' do
    before do
      allow(OpenHouseDateExtractor).to receive(:extract_date)
        .with('https://example-school.com')
        .and_return('invalid-date-format')
    end

    it 'logs the error and returns nil' do
      expect(Rails.logger).to receive(:error).with(/Failed to fetch open house date for #{school.name}:/)
      expect(school.fetch_open_house_date).to be_nil
    end
  end

  describe 'logging behavior' do
    before do
      allow(OpenHouseDateExtractor).to receive(:extract_date)
        .with('https://example-school.com')
        .and_return('2025-03-15')
    end

    it 'logs when no date is found' do
      allow(OpenHouseDateExtractor).to receive(:extract_date).and_return(nil)
      expect(Rails.logger).to receive(:info).with("School #{school.name}: No open house date found")
      school.fetch_open_house_date
    end

    it 'logs when date is not newer' do
      school.update!(open_school_date: '2025-04-01')
      expect(Rails.logger).to receive(:info).with(/New date .* is not newer than existing/)
      school.fetch_open_house_date
    end
  end
end
