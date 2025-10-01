require 'rails_helper'

RSpec.describe User, type: :model do
  describe 'associations' do
    it { should have_many(:subscriptions).dependent(:destroy) }
    it { should have_many(:schools).through(:subscriptions) }
  end

  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:email) }
    it { should validate_uniqueness_of(:email) }
    
    it 'validates email format' do
      user = build(:user, email: 'invalid-email')
      expect(user).not_to be_valid
      expect(user.errors[:email]).to include('is invalid')
    end

    it 'accepts valid email' do
      user = build(:user, email: 'test@example.com')
      expect(user).to be_valid
    end

    it { should have_secure_password }
  end

  describe '#subscribed_to?' do
    let(:user) { create(:user) }
    let(:school) { create(:school) }

    it 'returns true when user is subscribed to school' do
      user.subscribe_to(school)
      expect(user.subscribed_to?(school)).to be true
    end

    it 'returns false when user is not subscribed to school' do
      expect(user.subscribed_to?(school)).to be false
    end
  end

  describe '#subscribe_to' do
    let(:user) { create(:user) }
    let(:school) { create(:school) }

    it 'creates a subscription' do
      expect {
        user.subscribe_to(school)
      }.to change { user.subscriptions.count }.by(1)
    end

    it 'adds school to user schools' do
      user.subscribe_to(school)
      expect(user.schools).to include(school)
    end

    it 'does not create duplicate subscriptions' do
      user.subscribe_to(school)
      expect {
        user.subscribe_to(school)
      }.not_to change { user.subscriptions.count }
    end
  end

  describe '#unsubscribe_from' do
    let(:user) { create(:user) }
    let(:school) { create(:school) }

    before do
      user.subscribe_to(school)
    end

    it 'removes the subscription' do
      expect {
        user.unsubscribe_from(school)
      }.to change { user.subscriptions.count }.by(-1)
    end

    it 'removes school from user schools' do
      user.unsubscribe_from(school)
      expect(user.schools).not_to include(school)
    end
  end
end


