require 'rails_helper'

RSpec.describe Subscription, type: :model do
  describe 'associations' do
    it { should belong_to(:user) }
    it { should belong_to(:school) }
  end

  describe 'validations' do
    subject { create(:subscription) }
    it { should validate_uniqueness_of(:user_id).scoped_to(:school_id) }
  end

  describe 'unique user-school pair' do
    let(:user) { create(:user) }
    let(:school) { create(:school) }

    it 'allows one subscription per user-school pair' do
      create(:subscription, user: user, school: school)
      duplicate = build(:subscription, user: user, school: school)
      
      expect(duplicate).not_to be_valid
    end

    it 'allows same user to subscribe to different schools' do
      school2 = create(:school)
      create(:subscription, user: user, school: school)
      different_school_sub = build(:subscription, user: user, school: school2)
      
      expect(different_school_sub).to be_valid
    end

    it 'allows different users to subscribe to same school' do
      user2 = create(:user)
      create(:subscription, user: user, school: school)
      different_user_sub = build(:subscription, user: user2, school: school)
      
      expect(different_user_sub).to be_valid
    end
  end
end


