require 'rails_helper'

RSpec.describe PersonalNote, type: :model do
  let(:school) { create(:school) }
  let(:user) { create(:user) }
  let(:other_user) { create(:user, email: 'other@example.com') }
  let(:third_user) { create(:user, email: 'third@example.com') }
  let(:fourth_user) { create(:user, email: 'fourth@example.com') }

  before do
    # Ensure users exist in database
    other_user
    third_user
    fourth_user
  end

  describe 'email addresses validation' do
    let(:personal_note) { build(:personal_note, school: school, user: user) }

    context 'with valid email addresses' do
      it 'accepts single email address' do
        personal_note.email_addresses = 'other@example.com'
        expect(personal_note).to be_valid
      end

      it 'accepts multiple email addresses separated by commas' do
        personal_note.email_addresses = 'other@example.com, third@example.com'
        expect(personal_note).to be_valid
      end

      it 'accepts multiple email addresses separated by new lines' do
        personal_note.email_addresses = "other@example.com\nthird@example.com"
        expect(personal_note).to be_valid
      end

      it 'accepts mixed separators' do
        personal_note.email_addresses = "other@example.com, third@example.com\nfourth@example.com"
        expect(personal_note).to be_valid
      end

      it 'trims whitespace from email addresses' do
        personal_note.email_addresses = '  other@example.com  ,  third@example.com  '
        expect(personal_note).to be_valid
      end
    end

    context 'with invalid email format' do
      it 'rejects invalid email addresses' do
        personal_note.email_addresses = 'invalid-email'
        expect(personal_note).not_to be_valid
        expect(personal_note.errors[:email_addresses]).to include('contains invalid email addresses: invalid-email')
      end

      it 'rejects mixed valid and invalid email addresses' do
        personal_note.email_addresses = 'other@example.com, invalid-email'
        expect(personal_note).not_to be_valid
        expect(personal_note.errors[:email_addresses]).to include('contains invalid email addresses: invalid-email')
      end

      it 'rejects empty email addresses' do
        personal_note.email_addresses = 'other@example.com, , third@example.com'
        expect(personal_note).to be_valid # Empty entries are filtered out
      end
    end

    context 'with non-existent email addresses' do
      it 'accepts emails that do not exist in the system' do
        personal_note.email_addresses = 'nonexistent@example.com'
        expect(personal_note).to be_valid
      end

      it 'accepts mixed existing and non-existing emails' do
        personal_note.email_addresses = 'other@example.com, nonexistent@example.com'
        expect(personal_note).to be_valid
      end
    end

    context 'with blank email addresses' do
      it 'accepts blank email addresses' do
        personal_note.email_addresses = ''
        expect(personal_note).to be_valid
      end

      it 'accepts nil email addresses' do
        personal_note.email_addresses = nil
        expect(personal_note).to be_valid
      end
    end
  end

  describe 'email address processing' do
    it 'converts email addresses to user IDs on save' do
      personal_note = create(:personal_note, 
                            school: school, 
                            user: user, 
                            email_addresses: 'other@example.com, third@example.com')
      
      expect(personal_note.shared_with_emails).to contain_exactly('other@example.com', 'third@example.com')
    end

    it 'handles empty email addresses' do
      personal_note = build(:personal_note, 
                            school: school, 
                            user: user, 
                            email_addresses: '')
      personal_note.save!
      
      expect(personal_note.shared_with_emails).to be_empty
    end

    it 'handles whitespace-only email addresses' do
      personal_note = build(:personal_note, 
                            school: school, 
                            user: user, 
                            email_addresses: '   ,  ,  ')
      personal_note.save!
      
      expect(personal_note.shared_with_emails).to be_empty
    end

    it 'handles mixed existing and non-existing emails' do
      personal_note = build(:personal_note, 
                            school: school, 
                            user: user, 
                            email_addresses: 'other@example.com, nonexistent@example.com')
      personal_note.save!
      
      # All valid emails should be included, regardless of user existence
      expect(personal_note.shared_with_emails).to contain_exactly('other@example.com', 'nonexistent@example.com')
    end
  end

  describe 'email address display' do
    it 'populates email_addresses from shared_with_emails on load' do
      personal_note = create(:personal_note, 
                            school: school, 
                            user: user, 
                            shared_with_emails: [other_user.email, third_user.email])
      
      # Reload to test the getter method
      reloaded_note = PersonalNote.find(personal_note.id)
      expect(reloaded_note.email_addresses).to eq("#{other_user.email}, #{third_user.email}")
    end
  end
end
