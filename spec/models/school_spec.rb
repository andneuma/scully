require 'rails_helper'

RSpec.describe School, type: :model do
  describe 'associations' do
    it { should have_many(:matches).dependent(:destroy) }
    it { should have_many(:subscriptions).dependent(:destroy) }
    it { should have_many(:users).through(:subscriptions) }
  end

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:website) }
    it { should validate_presence_of(:address) }

    it 'validates website format' do
      school = build(:school, website: 'invalid-url')
      expect(school).not_to be_valid
      expect(school.errors[:website]).to include('is invalid')
    end

    it 'accepts valid http URL' do
      school = build(:school, website: 'http://example.com')
      expect(school).to be_valid
    end

    it 'accepts valid https URL' do
      school = build(:school, website: 'https://example.com')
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

    describe 'website_dates field' do
      it 'accepts any string value' do
        school = build(:school, website_dates: 'Some scraped date information')
        expect(school).to be_valid
      end

      it 'accepts nil website_dates' do
        school = build(:school, website_dates: nil)
        expect(school).to be_valid
      end

      it 'accepts blank website_dates' do
        school = build(:school, website_dates: '')
        expect(school).to be_valid
      end

      it 'accepts multiline text' do
        school = build(:school, website_dates: "Line 1\nLine 2\nLine 3")
        expect(school).to be_valid
      end

      it 'accepts long text' do
        long_text = 'A' * 1000
        school = build(:school, website_dates: long_text)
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
end


