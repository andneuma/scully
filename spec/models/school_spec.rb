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


