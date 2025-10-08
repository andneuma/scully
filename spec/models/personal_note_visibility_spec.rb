require 'rails_helper'

RSpec.describe PersonalNote, type: :model do
  let(:school) { create(:school) }
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let(:third_user) { create(:user) }

  describe 'visible_to_user scope' do
    let!(:public_note) { create(:personal_note, :public, school: school, user: user) }
    let!(:private_note) { create(:personal_note, :private, school: school, user: user) }
    let!(:shared_note) { create(:personal_note, school: school, user: user, shared_with_emails: [other_user.email]) }
    let!(:other_user_note) { create(:personal_note, :public, school: school, user: other_user) }

    context 'when user is logged in' do
      it 'returns public notes' do
        notes = PersonalNote.visible_to_user(user)
        expect(notes).to include(public_note)
        expect(notes).to include(other_user_note)
      end

      it 'returns user\'s own notes' do
        notes = PersonalNote.visible_to_user(user)
        expect(notes).to include(private_note)
      end

      it 'returns notes shared with user' do
        notes = PersonalNote.visible_to_user(other_user)
        expect(notes).to include(shared_note)
      end

      it 'does not return private notes from other users' do
        notes = PersonalNote.visible_to_user(third_user)
        expect(notes).not_to include(private_note)
      end
    end

    context 'when user is not logged in' do
      it 'returns only truly public notes (public with no shared users)' do
        notes = PersonalNote.visible_to_user(nil)
        expect(notes).to include(public_note)
        expect(notes).not_to include(private_note)
        expect(notes).not_to include(shared_note)
        expect(notes).to include(other_user_note)
      end
    end
  end
end
