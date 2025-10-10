require 'rails_helper'

RSpec.describe School, type: :model do
  describe 'associations' do
    it { should have_many(:matches).dependent(:destroy) }
    it { should have_many(:subscriptions).dependent(:destroy) }
    it { should have_many(:users).through(:subscriptions) }
    it { should have_many(:demand_statistics).dependent(:destroy) }
    it { should have_many(:school_school_types).dependent(:destroy) }
    it { should have_many(:school_types).through(:school_school_types) }
    
    it 'can access degrees through school_type' do
      school_type = create(:school_type)
      degree1 = create(:degree, abbreviation: 'Abitur')
      degree2 = create(:degree, abbreviation: 'MSA')
      school_type.degrees << [degree1, degree2]
      
      school = create(:school)
      school.school_types << school_type
      
      school.degrees << [degree1, degree2]
      expect(school.available_degrees).to include(degree1, degree2)
      expect(school.available_degrees.count).to eq(2)
    end
    
    it 'returns empty array when school has no school_type' do
      school = create(:school)
      expect(school.available_degrees).to eq([])
    end
  end

  describe 'school_types association' do
    let(:school) { create(:school) }
    let(:school_type1) { create(:school_type, name: 'ISS') }
    let(:school_type2) { create(:school_type, name: 'Gemeinschaftsschule') }

    it 'can have multiple school types' do
      school.school_types << [school_type1, school_type2]
      expect(school.school_types).to contain_exactly(school_type1, school_type2)
    end

    it 'returns school_type_names as array of strings' do
      school.school_types << [school_type1, school_type2]
      expect(school.school_type_names).to contain_exactly('ISS', 'Gemeinschaftsschule')
    end

    it 'returns empty array when no school types' do
      expect(school.school_type_names).to eq([])
    end
  end

  describe 'scopes' do
    let!(:school1) { create(:school) }
    let!(:school2) { create(:school) }
    let!(:school3) { create(:school) }
    let!(:school_type1) { create(:school_type, name: 'ISS') }
    let!(:school_type2) { create(:school_type, name: 'Gemeinschaftsschule') }
    let!(:school_type3) { create(:school_type, name: 'Gymnasium') }

    before do
      school1.school_types << school_type1
      school2.school_types << [school_type1, school_type2]
      school3.school_types << school_type3
    end

    it 'filters by school_type_id' do
      results = School.joins(:school_types).where(school_types: { id: school_type1.id })
      expect(results).to contain_exactly(school1, school2)
    end

    it 'filters by multiple school_type_ids' do
      results = School.joins(:school_types).where(school_types: { id: [school_type1.id, school_type3.id] })
      expect(results).to contain_exactly(school1, school2, school3)
    end
  end

  describe 'URL validation for school_websites_open_school' do
    let(:school) { build(:school) }

    context 'with valid HTTPS URLs' do
      it 'accepts single valid HTTPS URL' do
        school.school_websites_open_school = ['https://example.com']
        expect(school).to be_valid
      end

      it 'accepts multiple valid HTTPS URLs' do
        school.school_websites_open_school = ['https://example.com', 'https://test.org/events']
        expect(school).to be_valid
      end

      it 'accepts URLs with paths and query parameters' do
        school.school_websites_open_school = ['https://example.com/events?date=2024']
        expect(school).to be_valid
      end
    end

    context 'with invalid URLs' do
      it 'rejects HTTP URLs' do
        school.school_websites_open_school = ['http://example.com']
        expect(school).not_to be_valid
        expect(school.errors[:school_websites_open_school]).to include(I18n.t('forms.invalid_urls', urls: 'http://example.com'))
      end

      it 'rejects FTP URLs' do
        school.school_websites_open_school = ['ftp://example.com']
        expect(school).not_to be_valid
        expect(school.errors[:school_websites_open_school]).to include(I18n.t('forms.invalid_urls', urls: 'ftp://example.com'))
      end

      it 'rejects malformed URLs' do
        school.school_websites_open_school = ['not-a-url']
        expect(school).not_to be_valid
        expect(school.errors[:school_websites_open_school]).to include(I18n.t('forms.invalid_urls', urls: 'not-a-url'))
      end

      it 'rejects URLs without host' do
        school.school_websites_open_school = ['https://']
        expect(school).not_to be_valid
        expect(school.errors[:school_websites_open_school]).to include(I18n.t('forms.invalid_urls', urls: 'https://'))
      end

      it 'rejects mixed valid and invalid URLs' do
        school.school_websites_open_school = ['https://example.com', 'http://invalid.com']
        expect(school).not_to be_valid
        expect(school.errors[:school_websites_open_school]).to include(I18n.t('forms.invalid_urls', urls: 'http://invalid.com'))
      end

      it 'rejects empty URLs' do
        school.school_websites_open_school = ['']
        expect(school).not_to be_valid
        expect(school.errors[:school_websites_open_school]).to include(I18n.t('forms.invalid_urls', urls: ''))
      end
    end

    context 'with empty array' do
      it 'accepts empty array' do
        school.school_websites_open_school = []
        expect(school).to be_valid
      end
    end
  end

  describe 'demand statistics' do
    let(:school) { create(:school) }

    describe '#current_demand' do
      it 'returns most recent demand statistic' do
        allow(DemandStatistic).to receive(:current_school_year).and_return('25/26')
        
        create(:demand_statistic, school: school, school_year: '24/25')
        current = create(:demand_statistic, school: school, school_year: '25/26')
        
        expect(school.current_demand).to eq(current)
      end

      it 'returns nil when no demand statistics exist' do
        expect(school.current_demand).to be_nil
      end
    end

    describe '#has_demand_data?' do
      it 'returns true when school has demand statistics' do
        create(:demand_statistic, school: school)
        expect(school.has_demand_data?).to be true
      end

      it 'returns false when school has no demand statistics' do
        expect(school.has_demand_data?).to be false
      end
    end
  end

  describe 'degrees_override' do
    let!(:school_type) { create(:school_type) }
    let!(:abitur) { create(:degree, abbreviation: 'Abitur', name: 'Allgemeine Hochschulreife') }
    let!(:msa) { create(:degree, abbreviation: 'MSA', name: 'Mittlerer Schulabschluss') }
    let!(:bbr) { create(:degree, abbreviation: 'BBR', name: 'Berufsbildungsreife') }
    let!(:ebbr) { create(:degree, abbreviation: 'EBBR', name: 'Erweiterte Berufsbildungsreife') }
    let(:school) { create(:school) }
    
    before do
      school.school_types << school_type
      # Set up default degrees for school_type
      school_type.degrees << [abitur, msa]
    end

    describe '#available_degrees' do
      context 'without override' do
        it 'returns school degrees' do
          # Set up school degrees directly
          school.degrees << [abitur, msa]
          expect(school.available_degrees).to match_array([abitur, msa])
        end
      end

      context 'with override set' do
        it 'returns override degrees instead of school degrees' do
          school.degrees_override = [bbr.id, ebbr.id]
          school.save!

          expect(school.available_degrees).to match_array([bbr, ebbr])
          expect(school.available_degrees).not_to include(abitur, msa)
        end
      end

      context 'with empty override' do
        it 'returns school degrees' do
          school.degrees_override = []
          school.degrees << [abitur, msa]
          school.save!

          expect(school.available_degrees).to match_array([abitur, msa])
        end
      end
    end

    describe '#degrees_override=' do
      context 'with degree IDs' do
        it 'sets override using degree IDs' do
          school.degrees_override = [bbr.id, ebbr.id]
          school.save!

          expect(school.degrees_override).to eq([bbr.id, ebbr.id])
          expect(school.available_degrees).to match_array([bbr, ebbr])
        end
      end

      context 'with degree abbreviations' do
        it 'sets override using degree abbreviations' do
          school.degrees_override = ['BBR', 'EBBR']
          school.save!

          expect(school.degrees_override).to eq([bbr.id, ebbr.id])
          expect(school.available_degrees).to match_array([bbr, ebbr])
        end
      end

      context 'with mixed IDs and abbreviations' do
        it 'handles mixed input' do
          school.degrees_override = [bbr.id, 'EBBR']
          school.save!

          expect(school.degrees_override).to eq([bbr.id, ebbr.id])
          expect(school.available_degrees).to match_array([bbr, ebbr])
        end
      end

      context 'with invalid abbreviations' do
        it 'ignores invalid abbreviations' do
          school.degrees_override = ['BBR', 'INVALID', 'EBBR']
          school.save!

          expect(school.degrees_override).to eq([bbr.id, ebbr.id])
          expect(school.available_degrees).to match_array([bbr, ebbr])
        end
      end

      context 'with nil' do
        it 'clears the override' do
          school.degrees << [abitur, msa]
          school.degrees_override = [bbr.id]
          school.save!
          expect(school.has_degrees_override?).to be true

          school.degrees_override = nil
          school.save!

          expect(school.degrees_override).to eq([])
          expect(school.has_degrees_override?).to be false
          expect(school.available_degrees).to match_array([abitur, msa])
        end
      end

      context 'with empty array' do
        it 'clears the override' do
          school.degrees << [abitur, msa]
          school.degrees_override = [bbr.id]
          school.save!
          expect(school.has_degrees_override?).to be true

          school.degrees_override = []
          school.save!

          expect(school.degrees_override).to eq([])
          expect(school.has_degrees_override?).to be false
          expect(school.available_degrees).to match_array([abitur, msa])
        end
      end
    end

    describe '#has_degrees_override?' do
      it 'returns false when no override is set' do
        expect(school.has_degrees_override?).to be false
      end

      it 'returns true when override is set' do
        school.degrees_override = [bbr.id]
        school.save!

        expect(school.has_degrees_override?).to be true
      end

      it 'returns false when override is empty array' do
        school.degrees_override = []
        school.save!

        expect(school.has_degrees_override?).to be false
      end

      it 'returns false when override is nil' do
        school.degrees_override = nil
        school.save!

        expect(school.has_degrees_override?).to be false
      end
    end

    describe 'persistence' do
      it 'persists override across reloads' do
        school.degrees_override = ['BBR', 'EBBR']
        school.save!

        reloaded_school = School.find(school.id)
        expect(reloaded_school.degrees_override).to eq([bbr.id, ebbr.id])
        expect(reloaded_school.available_degrees).to match_array([bbr, ebbr])
      end
    end

    describe 'edge cases' do
      it 'handles school without school_type but with override' do
        school_without_type = create(:school)
        school_without_type.degrees_override = [abitur.id]
        school_without_type.save!

        expect(school_without_type.available_degrees).to match_array([abitur])
      end

      it 'handles school_type with no degrees but with override' do
        empty_school_type = create(:school_type)
        school_with_empty_type = create(:school)
        school_with_empty_type.school_types << empty_school_type
        school_with_empty_type.degrees_override = [msa.id]
        school_with_empty_type.save!

        expect(school_with_empty_type.available_degrees).to match_array([msa])
      end
    end
  end

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:school_website) }
    it { should validate_presence_of(:address) }

    it 'validates school_website format' do
      school = build(:school, school_website: 'invalid-url')
      expect(school).not_to be_valid
      expect(school.errors[:school_website]).to include('is invalid')
    end

    it 'accepts valid http URL for school_website' do
      school = build(:school, school_website: 'http://example.com')
      expect(school).to be_valid
    end

    it 'accepts valid https URL for school_website' do
      school = build(:school, school_website: 'https://example.com')
      expect(school).to be_valid
    end

    describe 'open_school_date validation' do
      it 'accepts valid YYYY-MM-DD format' do
        school = build(:school, open_school_date: '2025-01-15')
        expect(school).to be_valid
      end

      it 'accepts nil open_school_date' do
        school = build(:school, open_school_date: nil)
        expect(school).to be_valid
      end

      it 'accepts blank open_school_date' do
        school = build(:school, open_school_date: '')
        expect(school).to be_valid
      end

      it 'rejects invalid date format' do
        school = build(:school, open_school_date: '15-01-2025')
        expect(school).not_to be_valid
        expect(school.errors[:open_school_date]).to include('must be in YYYY-MM-DD format')
      end

      it 'rejects invalid date format with slashes' do
        school = build(:school, open_school_date: '2025/01/15')
        expect(school).not_to be_valid
        expect(school.errors[:open_school_date]).to include('must be in YYYY-MM-DD format')
      end

      it 'rejects invalid date format with spaces' do
        school = build(:school, open_school_date: '2025 01 15')
        expect(school).not_to be_valid
        expect(school.errors[:open_school_date]).to include('must be in YYYY-MM-DD format')
      end

      it 'rejects non-date strings' do
        school = build(:school, open_school_date: 'not-a-date')
        expect(school).not_to be_valid
        expect(school.errors[:open_school_date]).to include('must be in YYYY-MM-DD format')
      end
    end

    describe 'school_websites_open_school field' do
      it 'accepts array of valid HTTPS URLs' do
        school = build(:school, school_websites_open_school: ['https://example.com', 'https://test.org/events'])
        expect(school).to be_valid
      end

      it 'accepts empty array' do
        school = build(:school, school_websites_open_school: [])
        expect(school).to be_valid
      end

      it 'accepts nil school_websites_open_school' do
        school = build(:school, school_websites_open_school: nil)
        expect(school).to be_valid
      end

      it 'accepts single valid HTTPS URL' do
        school = build(:school, school_websites_open_school: ['https://example.com'])
        expect(school).to be_valid
      end

      it 'rejects invalid URLs' do
        school = build(:school, school_websites_open_school: ['http://example.com', 'not-a-url'])
        expect(school).not_to be_valid
        expect(school.errors[:school_websites_open_school]).to include(I18n.t('forms.invalid_urls', urls: 'http://example.com, not-a-url'))
      end
    end

    describe 'school_websites_sources field' do
      it 'accepts array of source URLs' do
        sources = [
          'https://www.bildung.berlin.de/Schulverzeichnis/schuelerschaft.aspx',
          'https://www.bildung.berlin.de/Schulverzeichnis/schulpersonal.aspx'
        ]
        school = build(:school, school_websites_sources: sources)
        expect(school).to be_valid
      end

      it 'accepts empty array' do
        school = build(:school, school_websites_sources: [])
        expect(school).to be_valid
      end

      it 'accepts nil school_websites_sources' do
        school = build(:school, school_websites_sources: nil)
        expect(school).to be_valid
      end

      it 'accepts single source URL' do
        school = build(:school, school_websites_sources: ['https://example.com'])
        expect(school).to be_valid
      end

      it 'accepts mixed URL formats' do
        sources = [
          'https://www.bildung.berlin.de/Schulverzeichnis/schuelerschaft.aspx',
          'http://example.com',
          'https://berlin.de/schools'
        ]
        school = build(:school, school_websites_sources: sources)
        expect(school).to be_valid
      end
    end
  end

  describe 'scopes' do
    describe '.no_upcoming_date' do
      let!(:school_with_nil_date) { create(:school, open_school_date: nil) }
      let!(:school_with_past_date) { create(:school, open_school_date: '2020-01-01') }
      let!(:school_with_future_date) { create(:school, open_school_date: '2026-01-01') }
      let!(:school_with_today_date) { create(:school, open_school_date: Date.current.strftime('%Y-%m-%d')) }

      it 'includes schools with nil open_school_date' do
        expect(School.no_upcoming_date).to include(school_with_nil_date)
      end

      it 'includes schools with past open_school_date' do
        expect(School.no_upcoming_date).to include(school_with_past_date)
      end

      it 'excludes schools with future open_school_date' do
        expect(School.no_upcoming_date).not_to include(school_with_future_date)
      end

      it 'excludes schools with today open_school_date' do
        expect(School.no_upcoming_date).not_to include(school_with_today_date)
      end

      it 'returns only schools with no upcoming date' do
        result = School.no_upcoming_date
        expect(result).to contain_exactly(school_with_nil_date, school_with_past_date)
      end
    end
  end

  describe '#recent_matches' do
    let(:school) { create(:school) }
    
    it 'returns matches from the last week' do
      recent_match = create(:match, school: school, found_at: 3.days.ago)
      old_match = create(:match, school: school, found_at: 10.days.ago)
      
      expect(school.recent_matches).to include(recent_match)
      expect(school.recent_matches).not_to include(old_match)
    end

    it 'orders matches by found_at descending' do
      match1 = create(:match, school: school, found_at: 5.days.ago)
      match2 = create(:match, school: school, found_at: 2.days.ago)
      match3 = create(:match, school: school, found_at: 4.days.ago)
      
      expect(school.recent_matches.to_a).to eq([match2, match3, match1])
    end
  end

  describe 'geocoding' do
    let(:school) { create(:school, :with_geocoding, address: 'Atzpodienstraße 19, 10365 Berlin, Deutschland') }
    
    before do
      allow(GeocoderService).to receive(:geocode).and_return({
        latitude: 52.5169271,
        longitude: 13.4950339,
        address: 'Schule auf dem lichten Berg, 19, Atzpodienstraße, Bornitz-Viertel, Lichtenberg, Berlin, 10365, Deutschland',
        postal_code: '10365',
        district: 'Lichtenberg',
        street: '19 Atzpodienstraße',
        city: 'Berlin',
        country: 'Deutschland'
      })
    end

    it 'geocodes address on create' do
      expect(GeocoderService).to receive(:geocode).with('Atzpodienstraße 19, 10365 Berlin, Deutschland')
      school
    end

    it 'updates coordinates, address and geodata after geocoding' do
      school.reload
      expect(school.latitude).to be_within(0.0001).of(52.5169271)
      expect(school.longitude).to be_within(0.0001).of(13.4950339)
      expect(school.address).to include('Schule auf dem lichten Berg')
      expect(school.postal_code).to eq('10365')
      expect(school.district).to eq('Lichtenberg')
      expect(school.street).to eq('19 Atzpodienstraße')
      expect(school.city).to eq('Berlin')
      expect(school.country).to eq('Deutschland')
    end

    it 'geocodes address when address changes' do
      allow(GeocoderService).to receive(:geocode).and_return({
        latitude: 52.5200,
        longitude: 13.4000,
        address: 'New Address, Berlin, Deutschland',
        postal_code: '10115',
        district: 'Mitte',
        street: '1 Unter den Linden',
        city: 'Berlin',
        country: 'Deutschland'
      })
      
      school.update!(address: 'New Address, Berlin, Deutschland')
      school.reload
      
      expect(school.latitude).to eq(52.5200)
      expect(school.longitude).to eq(13.4000)
      expect(school.address).to eq('New Address, Berlin, Deutschland')
      expect(school.postal_code).to eq('10115')
      expect(school.district).to eq('Mitte')
      expect(school.street).to eq('1 Unter den Linden')
      expect(school.city).to eq('Berlin')
      expect(school.country).to eq('Deutschland')
    end

    it 'handles geocoding failure gracefully' do
      allow(GeocoderService).to receive(:geocode).and_return(nil)
      
      school = create(:school, :with_geocoding, address: 'Invalid Address')
      expect(school.latitude).to be_nil
      expect(school.longitude).to be_nil
      expect(school.postal_code).to be_nil
      expect(school.district).to be_nil
      expect(school.street).to be_nil
      expect(school.city).to be_nil
      expect(school.country).to be_nil
    end
  end

  describe 'specialization field' do
    it 'allows schools with same name but different specializations' do
      school1 = create(:school, name: "Test School", specialization: "Grundschule")
      school2 = create(:school, name: "Test School", specialization: "Gymnasium")
      
      expect(school1).to be_valid
      expect(school2).to be_valid
      expect(School.where(name: "Test School").count).to eq(2)
    end

    it 'allows schools with same name and no specialization' do
      school1 = create(:school, name: "Test School", specialization: nil)
      school2 = create(:school, name: "Test School", specialization: "Grundschule")
      
      expect(school1).to be_valid
      expect(school2).to be_valid
    end

    it 'allows blank specialization' do
      school = build(:school, specialization: nil)
      expect(school).to be_valid
      
      school = build(:school, specialization: "")
      expect(school).to be_valid
    end
  end


  describe '#current_school_year' do
    it 'returns the current school year in the correct format' do
      school = build(:school)
      
      # Mock the current date to ensure consistent testing
      allow(Date).to receive(:current).and_return(Date.new(2025, 1, 15))
      
      expect(school.current_school_year).to eq('25/26')
    end

    it 'returns the correct school year for different years' do
      school = build(:school)
      
      # Test with a different year
      allow(Date).to receive(:current).and_return(Date.new(2024, 6, 15))
      
      expect(school.current_school_year).to eq('24/25')
    end
  end

  describe '#available_degrees' do
    let(:school_type) { create(:school_type) }
    let(:degree1) { create(:degree, abbreviation: 'Abitur') }
    let(:degree2) { create(:degree, abbreviation: 'Mittlere Reife') }
    let(:school) { create(:school) }
    
    before do
      school.school_types << school_type
      school_type.degrees << [degree1, degree2]
    end

    it 'returns school degrees when no override is set' do
      school.degrees << [degree1, degree2]
      expect(school.available_degrees).to include(degree1, degree2)
    end

    it 'returns override degrees when degrees_override is set' do
      school.degrees_override = [degree1.id]
      expect(school.available_degrees).to eq([degree1])
    end

    it 'handles nil school_type gracefully' do
      school = create(:school)
      expect(school.available_degrees).to eq([])
    end
  end
end


