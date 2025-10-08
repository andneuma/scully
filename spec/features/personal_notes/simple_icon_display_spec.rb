require 'rails_helper'

RSpec.describe 'Personal Notes Icon Display', type: :feature do
  let(:school) { create(:school) }
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }

  before do
    login_user(user)
  end

  describe 'sharing status icons display correctly' do
    context 'when there are different types of notes' do
      let!(:public_note) { create(:personal_note, :public, school: school, user: user, title: 'Public Note', text: 'This is public') }
      let!(:private_note) { create(:personal_note, :private, school: school, user: user, title: 'Private Note', text: 'This is private') }
      let!(:shared_note) { create(:personal_note, :public, school: school, user: user, title: 'Shared Note', text: 'This is shared', shared_with_emails: [other_user.email]) }

      it 'displays correct icons for each note type' do
        visit school_path(school)
        
        # Check public note has globe icon
        within('.accordion-item', text: 'Public Note') do
          expect(page).to have_css('i.fas.fa-globe')
          expect(page).not_to have_css('i.fas.fa-key')
          expect(page).not_to have_css('i.fas.fa-share')
        end
        
        # Check private note has key icon
        within('.accordion-item', text: 'Private Note') do
          expect(page).to have_css('i.fas.fa-key')
          expect(page).not_to have_css('i.fas.fa-globe')
          expect(page).not_to have_css('i.fas.fa-share')
        end
        
        # Check shared note has share icon
        within('.accordion-item', text: 'Shared Note') do
          expect(page).to have_css('i.fas.fa-share')
          expect(page).not_to have_css('i.fas.fa-globe')
          expect(page).not_to have_css('i.fas.fa-key')
        end
      end
    end
  end
end
