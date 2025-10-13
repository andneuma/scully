require 'rails_helper'

RSpec.describe 'Schools DataTable Star Column', type: :feature, js: true do
  let!(:user) { create(:user) }
  let!(:school1) { create(:school, name: 'Test School 1') }
  let!(:school2) { create(:school, name: 'Test School 2') }

  before do
    # Subscribe user to school1
    create(:subscription, user: user, school: school1)
    
    # Visit schools path (authentication will be handled by the controller)
    visit schools_path
    expect(page).to have_css('#schools-table tbody tr', wait: 10)
  end

  describe 'star column display' do
    it 'displays empty stars for all schools when not authenticated' do
      # When not authenticated, all schools should show empty stars
      school1_row = page.find('tr', text: 'Test School 1')
      school2_row = page.find('tr', text: 'Test School 2')
      
      # Check for empty star icons
      within(school1_row) do
        expect(page).to have_css('.far.fa-star.text-muted')
        expect(page).to have_css('[title="Not subscribed"]')
      end
      
      within(school2_row) do
        expect(page).to have_css('.far.fa-star.text-muted')
        expect(page).to have_css('[title="Not subscribed"]')
      end
    end

    it 'has star column as first column' do
      # Check that the first column contains star icons
      expect(page).to have_css('#schools-table tbody tr td:first-child .fa-star', count: 2)
    end

    it 'displays correct number of columns' do
      # Should have 10 columns now (including the new star column)
      expect(page).to have_css('#schools-table thead th', count: 10)
    end

    it 'star column has proper styling' do
      school1_row = page.find('tr', text: 'Test School 1')
      
      within(school1_row) do
        star_icon = page.find('.far.fa-star.text-muted')
        expect(star_icon).to be_present
      end
    end
  end
end
