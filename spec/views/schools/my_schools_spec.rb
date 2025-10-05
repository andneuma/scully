require 'rails_helper'

RSpec.describe 'schools/my_schools', type: :view do
  # Include helper methods
  include ApplicationHelper
  
  let(:user) { create(:user) }
  let!(:subscribed_school1) { create(:school, name: 'Subscribed School 1') }
  let!(:subscribed_school2) { create(:school, name: 'Subscribed School 2') }

  before do
    # Create subscriptions for the user
    user.subscribe_to(subscribed_school1)
    user.subscribe_to(subscribed_school2)
    
    # Mock geocoding service to prevent real HTTP requests
    allow(GeocoderService).to receive(:geocode).and_return({
      latitude: 52.5200,
      longitude: 13.4050,
      address: 'Mock Address, Berlin, Germany',
      postal_code: '10115',
      district: 'Mitte',
      street: '1 Unter den Linden',
      city: 'Berlin',
      country: 'Deutschland'
    })
  end

  context 'when user has subscribed schools' do
    before do
      @schools = [subscribed_school1, subscribed_school2]
      # Set instance variables for helper methods
      @logged_in = true
      @current_user = user
      render
    end

    it 'displays the page title' do
      expect(rendered).to have_content(I18n.t('schools.my_schools.title'))
    end

    it 'displays the search form' do
      expect(rendered).to have_field('search')
    end

    it 'displays the school type filter' do
      expect(rendered).to have_select('school_type')
    end

    it 'renders school cards for subscribed schools' do
      expect(rendered).to have_content(subscribed_school1.name)
      expect(rendered).to have_content(subscribed_school2.name)
    end

    it 'includes school card partials' do
      expect(rendered).to have_css('.schools-container')
    end

    it 'displays search and filter controls' do
      expect(rendered).to have_css('.form-control')
      expect(rendered).to have_css('.form-select')
    end
  end

  context 'when user has no subscribed schools' do
    before do
      @schools = []
      # Set instance variables for helper methods
      @logged_in = true
      @current_user = user
      render
    end

    it 'displays count of zero schools' do
      expect(rendered).to have_content('0 Schulen gefunden')
    end

    it 'displays schools container' do
      expect(rendered).to have_css('.schools-container')
    end
  end

  context 'with search parameters' do
    before do
      @schools = [subscribed_school1]
      params[:search] = 'School 1'
      params[:sort] = 'name_asc'
      params[:school_type_id] = '1'
      # Set instance variables for helper methods
      @logged_in = true
      @current_user = user
      render
    end

    it 'preserves search parameter in form' do
      expect(rendered).to have_field('search', with: 'School 1')
    end
  end
end
