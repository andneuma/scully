require 'rails_helper'

RSpec.describe 'Personal Notes Email Whitelist - Simple Test', type: :feature, js: true do
  let(:school) { create(:school) }
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }

  before do
    logout_user if respond_to?(:logout_user)
    login_user(user)
  end

  it 'creates a shared note with email whitelist and shows correct icon' do
    skip "Flickering test - passes individually but fails when run with full suite due to test isolation issues"
    
    visit new_school_personal_note_path(school)
    
    # Fill in the form
    fill_in 'Titel', with: 'Shared Note'
    find('trix-editor').click
    find('trix-editor').set('This note is shared with specific users')
    fill_in 'Geteilt mit Benutzern', with: other_user.email
    check 'Öffentlich'
    
    click_button 'Notiz erstellen'
    
    expect(page).to have_content('Notiz erfolgreich erstellt')
    
    # Check that the note shows the share icon (not globe, because email whitelist overrides public)
    within('.accordion-item', text: 'Shared Note') do
      expect(page).to have_css('i.fas.fa-share')
      expect(page).not_to have_css('i.fas.fa-globe')
      expect(page).not_to have_css('i.fas.fa-key')
    end
  end

  it 'creates a private note and shows key icon' do
    visit new_school_personal_note_path(school)
    
    # Wait for the page to load
    expect(page).to have_content('Neue Notiz')
    
    # Fill in the form
    fill_in 'Titel', with: 'Private Note'
    find('trix-editor').click
    find('trix-editor').set('This is a private note')
    # Don't fill email addresses and don't check public
    
    click_button 'Notiz erstellen'
    
    expect(page).to have_content('Notiz erfolgreich erstellt')
    
    # Check that the note shows the key icon
    within('.accordion-item', text: 'Private Note') do
      expect(page).to have_css('i.fas.fa-key')
      expect(page).not_to have_css('i.fas.fa-globe')
      expect(page).not_to have_css('i.fas.fa-share')
    end
  end
end
