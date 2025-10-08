require 'rails_helper'

RSpec.describe PersonalNote, type: :model do
  let(:school) { create(:school) }
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }

  describe 'sharing_status method' do
    context 'when note is public with no shared users' do
      let(:note) { create(:personal_note, :public, school: school, user: user, shared_with_emails: []) }
      
      it 'returns :public' do
        expect(note.sharing_status).to eq(:public)
      end
    end

    context 'when note is public but has shared users' do
      let(:note) { create(:personal_note, :public, school: school, user: user, shared_with_emails: [other_user.email]) }
      
      it 'returns :shared' do
        expect(note.sharing_status).to eq(:shared)
      end
    end

    context 'when note is private with no shared users' do
      let(:note) { create(:personal_note, :private, school: school, user: user, shared_with_emails: []) }
      
      it 'returns :private' do
        expect(note.sharing_status).to eq(:private)
      end
    end

    context 'when note is private with shared users' do
      let(:note) { create(:personal_note, :private, school: school, user: user, shared_with_emails: [other_user.email]) }
      
      it 'returns :shared' do
        expect(note.sharing_status).to eq(:shared)
      end
    end
  end

  describe 'icon display logic' do
    it 'shows correct icon for public note' do
      note = create(:personal_note, :public, school: school, user: user, shared_with_emails: [])
      expect(note.sharing_status).to eq(:public)
    end

    it 'shows correct icon for shared note' do
      note = create(:personal_note, :public, school: school, user: user, shared_with_emails: [other_user.email])
      expect(note.sharing_status).to eq(:shared)
    end

    it 'shows correct icon for private note' do
      note = create(:personal_note, :private, school: school, user: user, shared_with_emails: [])
      expect(note.sharing_status).to eq(:private)
    end
  end
end
