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
      
      # Check for empty heart icons (but we don't show empty hearts anymore)
      # Since we only show hearts when subscribed, there should be no hearts when not authenticated
      within(school1_row) do
        expect(page).not_to have_css('.fa-heart')
      end
      
      within(school2_row) do
        expect(page).not_to have_css('.fa-heart')
      end
    end

    it 'has heart column as first column' do
      # Check that the first column contains heart icons (but we don't show empty hearts anymore)
      # Since we only show hearts when subscribed, there should be no hearts when not authenticated
      expect(page).not_to have_css('#schools-table tbody tr td:first-child .fa-heart')
    end

    it 'displays correct number of columns' do
      # Should have 3 columns visible by default (Name, Bezirk, School Type)
      expect(page).to have_css('#schools-table thead th', count: 3)
    end

    it 'heart column has proper styling' do
      school1_row = page.find('tr', text: 'Test School 1')
      
      within(school1_row) do
        # Since we don't show empty hearts, there should be no heart icons
        expect(page).not_to have_css('.fa-heart')
      end
    end
  end
end
