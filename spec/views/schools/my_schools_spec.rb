require 'rails_helper'

RSpec.describe 'schools/my_schools', type: :view do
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
      # Mock the helper methods
      allow(view).to receive(:logged_in?).and_return(true)
      allow(view).to receive(:current_user).and_return(user)
      render
    end

    it 'displays the page title' do
      expect(rendered).to have_content(I18n.t('schools.my_schools'))
    end

    it 'displays a back button to all schools' do
      expect(rendered).to have_link(I18n.t('schools.back_to_all_schools'), href: schools_path)
    end

    it 'displays the search form' do
      expect(rendered).to have_field('search', placeholder: 'Name der Schule')
    end

    it 'displays the sort dropdown' do
      expect(rendered).to have_content(I18n.t('schools.sort_by'))
    end

    it 'displays the school type filter' do
      expect(rendered).to have_content(I18n.t('schools.school_type'))
    end

    it 'renders school cards for subscribed schools' do
      expect(rendered).to have_content(subscribed_school1.name)
      expect(rendered).to have_content(subscribed_school2.name)
    end

    it 'includes school card partials' do
      expect(rendered).to have_css('.schools-container')
    end

    it 'displays search and filter controls' do
      expect(rendered).to have_css('.filter-panel')
      expect(rendered).to have_css('.dropdown')
      expect(rendered).to have_css('.input-group')
    end
  end

  context 'when user has no subscribed schools' do
    before do
      @schools = []
      # Mock the helper methods
      allow(view).to receive(:logged_in?).and_return(true)
      allow(view).to receive(:current_user).and_return(user)
      render
    end

    it 'displays empty state message' do
      expect(rendered).to have_content(I18n.t('schools.no_subscribed_schools'))
    end

    it 'displays empty state description' do
      expect(rendered).to have_content(I18n.t('schools.no_subscribed_schools_description'))
    end

    it 'displays link to browse all schools' do
      expect(rendered).to have_link(I18n.t('schools.browse_all_schools'), href: schools_path)
    end

    it 'displays star icon for empty state' do
      expect(rendered).to have_css('.fa-star.fa-3x')
    end

    it 'does not display school cards' do
      expect(rendered).not_to have_css('.schools-container')
    end
  end

  context 'with search parameters' do
    before do
      @schools = [subscribed_school1]
      params[:search] = 'School 1'
      params[:sort] = 'name_asc'
      params[:school_type_id] = '1'
      # Mock the helper methods
      allow(view).to receive(:logged_in?).and_return(true)
      allow(view).to receive(:current_user).and_return(user)
      render
    end

    it 'preserves search parameter in form' do
      expect(rendered).to have_field('search', with: 'School 1')
    end

    it 'preserves sort parameter in hidden field' do
      expect(rendered).to have_field('sort', with: 'name_asc', type: 'hidden')
    end

    it 'preserves school type parameter in hidden field' do
      expect(rendered).to have_field('school_type_id', with: '1', type: 'hidden')
    end
  end
end
