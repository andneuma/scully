require 'rails_helper'

RSpec.describe 'Personal Notes Display', type: :feature do
  let(:school) { create(:school) }
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }

  before do
    login_user(user)
  end

  describe 'displaying personal notes on school show page' do
    context 'when there are no personal notes' do
      it 'does not show the personal notes section' do
        visit school_path(school)
        expect(page).not_to have_content(I18n.t('personal_notes.title'))
      end
    end

    context 'when there are personal notes' do
      let!(:public_note) { create(:personal_note, :public, school: school, user: user, title: 'Public Note', text: 'This is a public note') }
      let!(:private_note) { create(:personal_note, :private, school: school, user: user, title: 'Private Note', text: 'This is a private note') }
      
      before do
        puts "Test setup - School ID: #{school.id}, User ID: #{user.id}"
        puts "Public note - School ID: #{public_note.school_id}, User ID: #{public_note.user_id}, Public: #{public_note.public?}"
        puts "Private note - School ID: #{private_note.school_id}, User ID: #{private_note.user_id}, Public: #{private_note.public?}"
      end

      it 'shows the personal notes section' do
        visit school_path(school)
        expect(page).to have_content(I18n.t('personal_notes.title'))
      end

      it 'displays all visible notes in accordion format' do
        visit school_path(school)
        
        # Debug output
        puts "Public note ID: #{public_note.id}"
        puts "Private note ID: #{private_note.id}"
        puts "Public note public?: #{public_note.public?}"
        puts "Private note public?: #{private_note.public?}"
        puts "Page content: #{page.text}"
        
        expect(page).to have_content('Public Note')
        expect(page).to have_content('Private Note')
        
        # Expand the accordions to see the content
        find('button[data-bs-target="#collapse' + public_note.id.to_s + '"]').click
        find('button[data-bs-target="#collapse' + private_note.id.to_s + '"]').click
        
        expect(page).to have_content('This is a public note')
        expect(page).to have_content('This is a private note')
      end

      it 'shows edit button for user\'s own notes' do
        visit school_path(school)
        
        # Check that edit buttons are present in the accordion headers
        expect(page).to have_link(I18n.t('personal_notes.edit_note'), count: 2)
      end

      it 'shows visibility badges' do
        visit school_path(school)
        
        expect(page).to have_content(I18n.t('personal_notes.public'))
        expect(page).to have_content(I18n.t('personal_notes.private'))
      end

      it 'shows author information' do
        visit school_path(school)
        
        expect(page).to have_content("#{I18n.t('personal_notes.by')} #{user.email}")
      end
    end

    context 'when viewing notes from other users' do
      let!(:other_user_note) { create(:personal_note, :public, school: school, user: other_user, title: 'Other User Note', text: 'This is from another user') }

      it 'shows notes from other users' do
        visit school_path(school)
        expect(page).to have_content('Other User Note')
        
        # Expand the accordion to see the content
        find('button[data-bs-target="#collapse' + other_user_note.id.to_s + '"]').click
        expect(page).to have_content('This is from another user')
      end

      it 'does not show edit button for other users\' notes' do
        visit school_path(school)
        
        within('.accordion-item', text: 'Other User Note') do
          expect(page).not_to have_link(I18n.t('personal_notes.edit_note'))
        end
      end

      it 'shows author information for other users\' notes' do
        visit school_path(school)
        
        expect(page).to have_content("#{I18n.t('personal_notes.by')} #{other_user.email}")
      end
    end

    context 'when user is not logged in' do
      before do
        logout_user
      end

      let!(:public_note) { create(:personal_note, :public, school: school, user: user, title: 'Public Note', text: 'This is a public note') }
      let!(:private_note) { create(:personal_note, :private, school: school, user: user, title: 'Private Note', text: 'This is a private note') }

      it 'shows only public notes' do
        visit school_path(school)
        
        expect(page).to have_content('Public Note')
        expect(page).not_to have_content('Private Note')
      end

      it 'does not show edit buttons' do
        visit school_path(school)
        
        expect(page).not_to have_link(I18n.t('personal_notes.edit_note'))
      end
    end
  end
end
