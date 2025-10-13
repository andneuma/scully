require 'rails_helper'

RSpec.feature 'Schools DataTable Subscription Stars', type: :feature do
  let!(:school1) { create(:school, name: 'Test School 1') }
  let!(:school2) { create(:school, name: 'Test School 2') }
  let!(:user) { create(:user) }

  before do
    # Create some schools for testing
    school1
    school2
  end

  context 'when user is not authenticated' do
    scenario 'shows no subscription stars' do
      visit schools_path
      
      # Wait for DataTable to load
      expect(page).to have_css('#schools-table')
      
      # Check that no hearts are visible in the DataTable
      within('#schools-table') do
        expect(page).not_to have_css('sup i.fa-heart')
      end
    end
  end

  # Note: Authentication testing in feature specs requires additional setup
  # For now, we're testing the basic behavior without authentication
  # The controller logic ensures that subscription_status is only set when current_user exists
end
