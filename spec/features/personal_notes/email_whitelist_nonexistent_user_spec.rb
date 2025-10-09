require 'rails_helper'

RSpec.describe 'Personal Notes Email Whitelist - Non-existent User', type: :feature, js: true do
  let(:school) { create(:school) }
  let(:user) { create(:user) }

  before do
    logout_user if respond_to?(:logout_user)
    login_user(user)
  end

  it 'creates a shared note with non-existent email and shows share icon' do
    skip "Flickering test - passes individually but fails when run with full suite due to test isolation issues"
    visit new_school_personal_note_path(school)
    
    # Wait for the page to load and check we're on the right page
    expect(page).to have_current_path(new_school_personal_note_path(school))
    expect(page).to have_content('Neue Notiz')
    
    # Fill in the form with a non-existent email
    fill_in 'Titel', with: 'Shared Note with Non-existent Email'
    find('trix-editor').click
    find('trix-editor').set('This note is shared with a non-existent user')
    fill_in 'Geteilt mit Benutzern', with: 'foo@bart.com'
    check 'Öffentlich'
    
    click_button 'Notiz erstellen'
    
    expect(page).to have_content('Notiz erfolgreich erstellt')
    
    # Check that the note shows the share icon (not globe, because email whitelist overrides public)
    within('.accordion-item', text: 'Shared Note with Non-existent Email') do
      expect(page).to have_css('i.fas.fa-share')
      expect(page).not_to have_css('i.fas.fa-globe')
      expect(page).not_to have_css('i.fas.fa-key')
    end
  end
end
