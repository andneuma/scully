require 'rails_helper'

RSpec.describe PersonalNote, type: :model do
  describe 'associations' do
    it { should belong_to(:school) }
    it { should belong_to(:user) }
    it { should have_rich_text(:text) }
  end

  describe 'validations' do
    it { should validate_presence_of(:title) }
    it { should validate_length_of(:title).is_at_most(255) }
    it { should validate_inclusion_of(:public).in_array([true, false]) }
    
    context 'when public is false with email addresses' do
      let(:user) { create(:user) }
      let(:school) { create(:school) }
      let(:personal_note) { build(:personal_note, user: user, school: school, public: false, email_addresses: 'user@example.com') }
      
      it 'allows creation with email addresses even if they do not exist in the system' do
        expect(personal_note).to be_valid
      end
    end
    
    context 'when public is true' do
      before do 
        subject.public = true
        subject.title = "Test Note"
        subject.school = build(:school)
        subject.user = build(:user)
      end
      it 'allows empty shared_with_users' do
        subject.shared_with_users = []
        expect(subject).to be_valid
      end
    end
  end

  describe 'scopes' do
    let!(:public_note) { create(:personal_note, :public) }
    let!(:private_note) { create(:personal_note, :private) }

    describe '.public_notes' do
      it 'returns only public notes' do
        expect(PersonalNote.public_notes).to include(public_note)
        expect(PersonalNote.public_notes).not_to include(private_note)
      end
    end

    describe '.private_notes' do
      it 'returns only private notes' do
        expect(PersonalNote.private_notes).to include(private_note)
        expect(PersonalNote.private_notes).not_to include(public_note)
      end
    end

    describe '.shared_with_user' do
      let!(:shared_user) { create(:user, email: 'shared@example.com') }
      let(:user_id) { shared_user.id }
      
      it 'returns notes shared with specific user' do
        # Create a note with actual user ID for testing
        note_with_actual_user = create(:personal_note, :private, email_addresses: 'shared@example.com')
        expect(PersonalNote.shared_with_user(user_id)).to include(note_with_actual_user)
        expect(PersonalNote.shared_with_user(user_id)).not_to include(public_note)
      end
    end
  end

  describe 'factory' do
    it 'creates a valid personal note' do
      note = build(:personal_note)
      expect(note).to be_valid
    end

    it 'creates a public note with trait' do
      note = build(:personal_note, :public)
      expect(note.public).to be true
      expect(note.shared_with_users).to eq([])
    end

    it 'creates a private note with trait' do
      note = build(:personal_note, :private)
      expect(note.public).to be false
      expect(note.shared_with_users).to eq([999])
    end
  end

  describe 'rich text' do
    it 'has rich text content' do
      note = create(:personal_note, :public)
      note.text = "This is <strong>rich text</strong> content."
      note.save!
      
      expect(note.text.to_s).to include('<strong>rich text</strong>')
    end
  end
end
