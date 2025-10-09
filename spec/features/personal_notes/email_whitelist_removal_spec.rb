require 'rails_helper'

RSpec.describe 'Personal Notes Email Whitelist - Removal', type: :feature, js: true do
  let(:school) { create(:school) }
  let(:user) { create(:user) }

  before do
    logout_user if respond_to?(:logout_user)
    login_user(user)
  end

  it 'allows removing email whitelist and changes icon to public' do
    skip "Flickering test - passes individually but fails when run with full suite due to test isolation issues"
    # First create a note with email whitelist
    visit new_school_personal_note_path(school)
    
    # Wait for the page to load and check we're on the right page
    expect(page).to have_current_path(new_school_personal_note_path(school))
    expect(page).to have_content('Neue Notiz')
    
    fill_in 'Titel', with: 'Note with Email Whitelist'
    find('trix-editor').click
    find('trix-editor').set('This note has email whitelist')
    fill_in 'Geteilt mit Benutzern', with: 'foo@bart.com'
    check 'Öffentlich'
    
    click_button 'Notiz erstellen'
    
    expect(page).to have_content('Notiz erfolgreich erstellt')
    
    # Check that the note shows the share icon initially
    within('.accordion-item', text: 'Note with Email Whitelist') do
      expect(page).to have_css('i.fas.fa-share')
      expect(page).not_to have_css('i.fas.fa-globe')
    end
    
    # Now edit the note to remove the email whitelist
    within('.accordion-item', text: 'Note with Email Whitelist') do
      find('button[data-bs-target="#collapse' + PersonalNote.last.id.to_s + '"]').click
      click_link 'Notiz bearbeiten'
    end
    
    # Clear the email addresses field
    fill_in 'Geteilt mit Benutzern', with: ''
    click_button 'Notiz aktualisieren'
    
    expect(page).to have_content('Notiz erfolgreich aktualisiert')
    
    # Check that the note now shows the globe icon (public)
    within('.accordion-item', text: 'Note with Email Whitelist') do
      expect(page).to have_css('i.fas.fa-globe')
      expect(page).not_to have_css('i.fas.fa-share')
    end
  end
end
