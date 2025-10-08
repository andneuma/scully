require 'rails_helper'

RSpec.describe 'Simple Personal Notes Display', type: :feature do
  let(:school) { create(:school) }
  let(:user) { create(:user) }

  before do
    login_user(user)
  end

  it 'displays personal notes correctly' do
    # Create notes directly
    public_note = PersonalNote.create!(
      title: 'Public Note', 
      text: 'This is a public note', 
      school: school, 
      user: user, 
      public: true, 
      shared_with_emails: []
    )
    
    private_note = PersonalNote.create!(
      title: 'Private Note', 
      text: 'This is a private note', 
      school: school, 
      user: user, 
      public: false, 
      shared_with_emails: []
    )
    
    puts "Created notes - Public: #{public_note.id}, Private: #{private_note.id}"
    puts "School ID: #{school.id}, User ID: #{user.id}"
    
    visit school_path(school)
    
    puts "Page content: #{page.text}"
    
    expect(page).to have_content('Public Note')
    expect(page).to have_content('Private Note')
  end
end
