require 'rails_helper'

RSpec.describe Match, type: :model do
  describe 'associations' do
    it { should belong_to(:school) }
  end

  describe 'validations' do
    it { should validate_presence_of(:phrase) }
    it { should validate_presence_of(:url) }
    it { should validate_presence_of(:found_at) }
  end

  describe 'scopes' do
    describe '.unnotified' do
      it 'returns only matches where notified is false' do
        notified_match = create(:match, notified: true)
        unnotified_match = create(:match, notified: false)
        
        expect(Match.unnotified).to include(unnotified_match)
        expect(Match.unnotified).not_to include(notified_match)
      end
    end

    describe '.recent' do
      it 'returns matches from the last week' do
        recent_match = create(:match, found_at: 3.days.ago)
        old_match = create(:match, found_at: 10.days.ago)
        
        expect(Match.recent).to include(recent_match)
        expect(Match.recent).not_to include(old_match)
      end
    end
  end

  describe '#mark_as_notified!' do
    let(:match) { create(:match, notified: false) }

    it 'sets notified to true' do
      match.mark_as_notified!
      expect(match.reload.notified).to be true
    end
  end
end


