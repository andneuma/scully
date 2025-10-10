require 'rails_helper'

RSpec.describe SchoolsController, type: :controller do
  let(:user) { create(:user) }
  let(:school) { create(:school) }
  
  # Mock geocoding service to prevent real HTTP requests
  before do
    allow(GeocoderService).to receive(:geocode).and_return({
      latitude: 52.5200,
      longitude: 13.4050,
      address: 'Mock Address, Berlin, Germany'
    })
  end

  describe 'GET #index' do
    it 'returns a successful response' do
      get :index
      expect(response).to be_successful
    end

    it 'assigns all schools to @schools' do
      school1 = create(:school)
      school2 = create(:school)
      get :index
      expect(assigns(:schools)).to match_array([school1, school2])
    end

    describe 'search functionality' do
      let!(:school1) { create(:school, name: 'Grundschule Berlin') }
      let!(:school2) { create(:school, name: 'Gymnasium München') }
      let!(:school3) { create(:school, name: 'Grundschule Hamburg') }

      it 'filters schools by search term' do
        get :index, params: { search: 'Grundschule' }
        expect(assigns(:schools)).to match_array([school1, school3])
      end

      it 'performs case-insensitive search' do
        get :index, params: { search: 'grundschule' }
        expect(assigns(:schools)).to match_array([school1, school3])
      end

      it 'returns empty results for non-matching search' do
        get :index, params: { search: 'NonExistent' }
        expect(assigns(:schools)).to be_empty
      end

      it 'returns all schools when search is empty' do
        get :index, params: { search: '' }
        expect(assigns(:schools)).to match_array([school1, school2, school3])
      end
    end

    describe 'school type filtering' do
      let!(:school_type1) { create(:school_type, name: 'Gemeinschaftsschule') }
      let!(:school_type2) { create(:school_type, name: 'Integrierte Sekundarschule (ISS)') }
      let!(:school_type3) { create(:school_type, name: 'Gymnasium') }
      let!(:school_with_one_type) { create(:school, name: 'Single Type School') }
      let!(:school_with_multiple_types) { create(:school, name: 'Multiple Types School') }
      let!(:school_with_different_type) { create(:school, name: 'Different Type School') }
      
      before do
        school_with_one_type.school_types << school_type1
        school_with_multiple_types.school_types << [school_type1, school_type2]
        school_with_different_type.school_types << school_type3
      end

      it 'filters by single school type' do
        get :index, params: { school_types: [school_type1.id] }
        expect(assigns(:schools)).to include(school_with_one_type)
        expect(assigns(:schools)).to include(school_with_multiple_types)
        expect(assigns(:schools)).not_to include(school_with_different_type)
      end

      it 'includes schools with multiple types when filtering by any of their types' do
        get :index, params: { school_types: [school_type2.id] }
        expect(assigns(:schools)).to include(school_with_multiple_types)
        expect(assigns(:schools)).not_to include(school_with_one_type)
        expect(assigns(:schools)).not_to include(school_with_different_type)
      end

      it 'filters by multiple school types' do
        get :index, params: { school_types: [school_type1.id, school_type3.id] }
        expect(assigns(:schools)).to include(school_with_one_type)
        expect(assigns(:schools)).to include(school_with_multiple_types)
        expect(assigns(:schools)).to include(school_with_different_type)
      end

      it 'shows all schools when no school type filter is applied' do
        get :index
        expect(assigns(:schools)).to include(school_with_one_type, school_with_multiple_types, school_with_different_type)
      end

      it 'shows correct school types for schools with multiple types' do
        get :index, params: { school_types: [school_type1.id] }
        multiple_types_school = assigns(:schools).find { |s| s.name == 'Multiple Types School' }
        expect(multiple_types_school.school_types).to include(school_type1, school_type2)
      end
    end

    describe 'sorting functionality' do
      let!(:school1) { create(:school, name: 'Alpha School', created_at: 3.days.ago) }
      let!(:school2) { create(:school, name: 'Beta School', created_at: 1.day.ago) }
      let!(:school3) { create(:school, name: 'Gamma School', created_at: 2.days.ago) }

      it 'sorts by name ascending' do
        get :index, params: { sort: 'name_asc' }
        expect(assigns(:schools)).to eq([school1, school2, school3])
      end

      it 'sorts by name descending' do
        get :index, params: { sort: 'name_desc' }
        expect(assigns(:schools)).to eq([school3, school2, school1])
      end

      it 'sorts by creation date ascending' do
        get :index, params: { sort: 'created_asc' }
        expect(assigns(:schools)).to eq([school1, school3, school2])
      end

      it 'sorts by creation date descending' do
        get :index, params: { sort: 'created_desc' }
        expect(assigns(:schools)).to eq([school2, school3, school1])
      end

      it 'defaults to name ascending when no sort specified' do
        get :index
        expect(assigns(:schools)).to eq([school1, school2, school3])
      end
    end

    describe 'combined search and sorting' do
      let!(:school1) { create(:school, name: 'Alpha Grundschule', created_at: 3.days.ago) }
      let!(:school2) { create(:school, name: 'Beta Gymnasium', created_at: 1.day.ago) }
      let!(:school3) { create(:school, name: 'Gamma Grundschule', created_at: 2.days.ago) }

      it 'filters by search then sorts by name' do
        get :index, params: { search: 'Grundschule', sort: 'name_asc' }
        expect(assigns(:schools)).to eq([school1, school3])
      end

      it 'filters by search then sorts by creation date' do
        get :index, params: { search: 'Grundschule', sort: 'created_desc' }
        expect(assigns(:schools)).to eq([school3, school1])
      end

      it 'sorts by name then filters by search' do
        get :index, params: { sort: 'name_asc', search: 'Grundschule' }
        expect(assigns(:schools)).to eq([school1, school3])
      end

      it 'maintains both search and sort parameters' do
        get :index, params: { search: 'Grundschule', sort: 'name_desc' }
        expect(assigns(:schools)).to eq([school3, school1])
      end
    end
  end

  describe 'GET #show' do
    it 'returns a successful response' do
      get :show, params: { id: school.id }
      expect(response).to be_successful
    end

    it 'assigns the requested school to @school' do
      get :show, params: { id: school.id }
      expect(assigns(:school)).to eq(school)
    end

    it 'assigns recent matches' do
      match = create(:match, school: school, found_at: 2.days.ago)
      get :show, params: { id: school.id }
      expect(assigns(:recent_matches)).to include(match)
    end
  end

  describe 'GET #new' do
    context 'when user is logged in' do
      before { login_user(user) }

      it 'returns a successful response' do
        get :new
        expect(response).to be_successful
      end

      it 'assigns a new school to @school' do
        get :new
        expect(assigns(:school)).to be_a_new(School)
      end
    end

    context 'when user is not logged in' do
      before { session[:user_id] = nil }
      
      it 'redirects to login page' do
        get :new
        expect(response).to redirect_to(login_path)
      end
    end
  end

  describe 'POST #create' do
    context 'when user is logged in' do
      before { login_user(user) }

      context 'with valid attributes' do
        let(:valid_attributes) do
          {
            name: 'Test School',
            address: '123 Test St',
            school_website: 'https://example.com'
          }
        end

        it 'creates a new school' do
          expect {
            post :create, params: { school: valid_attributes }
          }.to change(School, :count).by(1)
        end

        it 'redirects to the school show page' do
          post :create, params: { school: valid_attributes }
          expect(response).to redirect_to(School.last)
        end
      end

      context 'with invalid attributes' do
        let(:invalid_attributes) do
          {
            name: '',
            address: '',
            website: 'invalid-url'
          }
        end

        it 'does not create a new school' do
          expect {
            post :create, params: { school: invalid_attributes }
          }.not_to change(School, :count)
        end

        it 'renders the new template' do
          post :create, params: { school: invalid_attributes }
          expect(response).to render_template(:new)
        end
      end
    end

    context 'when user is not logged in' do
      before { session[:user_id] = nil }
      
      it 'redirects to login page' do
        post :create, params: { school: { name: 'Test' } }
        expect(response).to redirect_to(login_path)
      end
    end
  end

  describe 'GET #edit' do
    context 'when user is logged in' do
      before { login_user(user) }

      it 'returns a successful response' do
        get :edit, params: { id: school.id }
        expect(response).to be_successful
      end
    end

    context 'when user is not logged in' do
      before { session[:user_id] = nil }
      
      it 'redirects to login page' do
        get :edit, params: { id: school.id }
        expect(response).to redirect_to(login_path)
      end
    end
  end

  describe 'PATCH #update' do
    context 'when user is logged in' do
      before do
        login_user(user)
        create(:school_type, name: 'Grundschule')
        create(:school_type, name: 'Gymnasium')
      end

      context 'with valid attributes' do
        let(:new_attributes) do
          {
            name: 'Updated School Name',
            address: 'Updated Address',
            website: 'https://updated.com'
          }
        end

        it 'updates the school' do
          patch :update, params: { id: school.id, school: new_attributes }
          school.reload
          expect(school.name).to eq('Updated School Name')
        end

        it 'redirects to the school show page' do
          patch :update, params: { id: school.id, school: new_attributes }
          expect(response).to redirect_to(school)
        end
      end

      context 'with invalid attributes' do
        let(:invalid_attributes) { { name: '' } }

        it 'does not update the school' do
          original_name = school.name
          patch :update, params: { id: school.id, school: invalid_attributes }
          school.reload
          expect(school.name).to eq(original_name)
        end

        it 'renders the edit template' do
          patch :update, params: { id: school.id, school: invalid_attributes }
          expect(response).to render_template(:edit)
        end

        it 'sets @school_types for the form' do
          patch :update, params: { id: school.id, school: invalid_attributes }
          expect(assigns(:school_types)).to be_present
        end
      end

      context 'with invalid URLs in school_websites_open_school' do
        let(:invalid_url_attributes) do
          {
            name: 'Test School',
            address: 'Test Address',
            school_website: 'https://test.com',
            school_websites_open_school: 'https://fooo.bar, http:/goooge.de'
          }
        end

        it 'does not update the school' do
          original_websites = school.school_websites_open_school
          patch :update, params: { id: school.id, school: invalid_url_attributes }
          school.reload
          expect(school.school_websites_open_school).to eq(original_websites)
        end

        it 'renders the edit template' do
          patch :update, params: { id: school.id, school: invalid_url_attributes }
          expect(response).to render_template(:edit)
        end

        it 'sets @school_types for the form' do
          patch :update, params: { id: school.id, school: invalid_url_attributes }
          expect(assigns(:school_types)).to be_present
        end

        it 'adds validation errors to the school' do
          patch :update, params: { id: school.id, school: invalid_url_attributes }
          expect(assigns(:school).errors[:school_websites_open_school]).to be_present
        end
      end
    end

    context 'when user is not logged in' do
      before { session[:user_id] = nil }
      
      it 'redirects to login page' do
        patch :update, params: { id: school.id, school: { name: 'Test' } }
        expect(response).to redirect_to(login_path)
      end
    end
  end

  describe 'DELETE #destroy' do
    context 'when user is logged in' do
      before { login_user(user) }

      it 'destroys the school' do
        school_to_delete = create(:school)
        expect {
          delete :destroy, params: { id: school_to_delete.id }
        }.to change(School, :count).by(-1)
      end

      it 'redirects to schools index' do
        delete :destroy, params: { id: school.id }
        expect(response).to redirect_to(schools_url)
      end
    end

    context 'when user is not logged in' do
      before { session[:user_id] = nil }
      
      it 'redirects to login page' do
        delete :destroy, params: { id: school.id }
        expect(response).to redirect_to(login_path)
      end
    end
  end

  describe 'POST #subscribe' do
    context 'when user is logged in' do
      before { login_user(user) }

      it 'creates a subscription' do
        expect {
          post :subscribe, params: { id: school.id }
        }.to change(user.subscriptions, :count).by(1)
      end

      it 'redirects to school show page' do
        post :subscribe, params: { id: school.id }
        expect(response).to redirect_to(school)
      end
    end

    context 'when user is not logged in' do
      before { session[:user_id] = nil }
      
      it 'redirects to login page' do
        post :subscribe, params: { id: school.id }
        expect(response).to redirect_to(login_path)
      end
    end
  end

  describe 'DELETE #unsubscribe' do
    context 'when user is logged in' do
      before do
        login_user(user)
        user.subscribe_to(school)
      end

      it 'removes the subscription' do
        expect {
          delete :unsubscribe, params: { id: school.id }
        }.to change(user.subscriptions, :count).by(-1)
      end

      it 'redirects to school show page' do
        delete :unsubscribe, params: { id: school.id }
        expect(response).to redirect_to(school)
      end
    end

    context 'when user is not logged in' do
      before { session[:user_id] = nil }
      
      it 'redirects to login page' do
        delete :unsubscribe, params: { id: school.id }
        expect(response).to redirect_to(login_path)
      end
    end
  end

  describe 'GET #my_schools' do
    let(:user) { create(:user) }
    let!(:subscribed_school1) { create(:school, name: 'Subscribed School 1') }
    let!(:subscribed_school2) { create(:school, name: 'Subscribed School 2') }
    let!(:unsubscribed_school) { create(:school, name: 'Unsubscribed School') }

    before do
      # Create subscriptions for the user
      user.subscribe_to(subscribed_school1)
      user.subscribe_to(subscribed_school2)
    end

    context 'when user is not logged in' do
      before { session[:user_id] = nil }
      
      it 'redirects to login page' do
        get :my_schools
        expect(response).to redirect_to(login_path)
      end
    end

    context 'when user is logged in' do
      before { session[:user_id] = user.id }

      it 'returns a successful response' do
        get :my_schools
        expect(response).to be_successful
      end

      it 'assigns only subscribed schools to @schools' do
        get :my_schools
        expect(assigns(:schools)).to match_array([subscribed_school1, subscribed_school2])
        expect(assigns(:schools)).not_to include(unsubscribed_school)
      end

      describe 'search functionality' do
        it 'filters schools by name' do
          get :my_schools, params: { search: 'School 1' }
          expect(assigns(:schools)).to include(subscribed_school1)
          expect(assigns(:schools)).not_to include(subscribed_school2)
        end

        it 'returns empty results for non-matching search' do
          get :my_schools, params: { search: 'Non-existent' }
          expect(assigns(:schools)).to be_empty
        end

        it 'performs case-insensitive search' do
          get :my_schools, params: { search: 'school 1' }
          expect(assigns(:schools)).to include(subscribed_school1)
        end
      end

      describe 'school type filtering' do
        let!(:school_type1) { create(:school_type, name: 'Grundschule') }
        let!(:school_type2) { create(:school_type, name: 'Gymnasium') }
        let!(:typed_school1) { create(:school, name: 'Typed School 1') }
        let!(:typed_school2) { create(:school, name: 'Typed School 2') }
        
        before do
          typed_school1.school_types << school_type1
          typed_school2.school_types << school_type2
          user.subscribe_to(typed_school1)
          user.subscribe_to(typed_school2)
        end

        it 'filters by school type' do
          get :my_schools, params: { school_type_id: school_type1.id }
          expect(assigns(:schools)).to include(typed_school1)
          expect(assigns(:schools)).not_to include(typed_school2)
        end

        it 'shows all schools when no school type filter is applied' do
          get :my_schools
          expect(assigns(:schools)).to include(typed_school1, typed_school2)
        end
      end

      describe 'multiple school types filtering' do
        let!(:school_type1) { create(:school_type, name: 'Gemeinschaftsschule') }
        let!(:school_type2) { create(:school_type, name: 'Integrierte Sekundarschule (ISS)') }
        let!(:school_type3) { create(:school_type, name: 'Gymnasium') }
        let!(:school_with_one_type) { create(:school, name: 'Single Type School') }
        let!(:school_with_multiple_types) { create(:school, name: 'Multiple Types School') }
        let!(:school_with_different_type) { create(:school, name: 'Different Type School') }
        
        before do
          school_with_one_type.school_types << school_type1
          school_with_multiple_types.school_types << [school_type1, school_type2]
          school_with_different_type.school_types << school_type3
          user.subscribe_to(school_with_one_type)
          user.subscribe_to(school_with_multiple_types)
          user.subscribe_to(school_with_different_type)
        end

        it 'includes schools with multiple types when filtering by any of their types' do
          get :my_schools, params: { school_type_id: school_type1.id }
          expect(assigns(:schools)).to include(school_with_one_type)
          expect(assigns(:schools)).to include(school_with_multiple_types)
          expect(assigns(:schools)).not_to include(school_with_different_type)
        end

        it 'includes schools with multiple types when filtering by their other type' do
          get :my_schools, params: { school_type_id: school_type2.id }
          expect(assigns(:schools)).to include(school_with_multiple_types)
          expect(assigns(:schools)).not_to include(school_with_one_type)
          expect(assigns(:schools)).not_to include(school_with_different_type)
        end

        it 'shows correct school types for schools with multiple types' do
          get :my_schools, params: { school_type_id: school_type1.id }
          multiple_types_school = assigns(:schools).find { |s| s.name == 'Multiple Types School' }
          expect(multiple_types_school.school_types).to include(school_type1, school_type2)
        end
      end

      describe 'sorting functionality' do
        before do
          subscribed_school1.update!(name: 'Alpha School')
          subscribed_school2.update!(name: 'Beta School')
        end

        it 'sorts by name ascending by default' do
          get :my_schools
          schools = assigns(:schools)
          expect(schools.first).to eq(subscribed_school1)
          expect(schools.last).to eq(subscribed_school2)
        end

        it 'sorts by name descending when requested' do
          get :my_schools, params: { sort: 'name_desc' }
          schools = assigns(:schools)
          expect(schools.first).to eq(subscribed_school2)
          expect(schools.last).to eq(subscribed_school1)
        end

        it 'sorts by creation date descending when requested' do
          # Use update_column to bypass callbacks and ensure timestamps are set
          subscribed_school1.update_column(:created_at, 2.days.ago)
          subscribed_school2.update_column(:created_at, 1.day.ago)
          
          get :my_schools, params: { sort: 'created_desc' }
          schools = assigns(:schools)
          # Check that the sorting is by created_at desc (newer first)
          expect(schools.first.created_at).to be > schools.last.created_at
        end

        it 'sorts by creation date ascending when requested' do
          # Use update_column to bypass callbacks and ensure timestamps are set
          subscribed_school1.update_column(:created_at, 2.days.ago)
          subscribed_school2.update_column(:created_at, 1.day.ago)
          
          get :my_schools, params: { sort: 'created_asc' }
          schools = assigns(:schools)
          # Check that the sorting is by created_at asc (older first)
          expect(schools.first.created_at).to be < schools.last.created_at
        end

        it 'sorts by open school date ascending when requested' do
          subscribed_school1.update!(open_school_date: '2024-12-01')
          subscribed_school2.update!(open_school_date: '2024-11-01')
          
          get :my_schools, params: { sort: 'date_asc' }
          schools = assigns(:schools)
          expect(schools.first).to eq(subscribed_school2)
          expect(schools.last).to eq(subscribed_school1)
        end

        it 'sorts by open school date descending when requested' do
          subscribed_school1.update!(open_school_date: '2024-12-01')
          subscribed_school2.update!(open_school_date: '2024-11-01')
          
          get :my_schools, params: { sort: 'date_desc' }
          schools = assigns(:schools)
          expect(schools.first).to eq(subscribed_school1)
          expect(schools.last).to eq(subscribed_school2)
        end
      end

      describe 'combined search and sorting' do
        let!(:search_school1) { create(:school, name: 'Search Alpha') }
        let!(:search_school2) { create(:school, name: 'Search Beta') }

        before do
          user.subscribe_to(search_school1)
          user.subscribe_to(search_school2)
        end

        it 'applies both search and sorting' do
          get :my_schools, params: { search: 'Search', sort: 'name_desc' }
          schools = assigns(:schools)
          expect(schools).to include(search_school1, search_school2)
          expect(schools.first).to eq(search_school2) # Beta comes before Alpha in desc order
          expect(schools.last).to eq(search_school1)
        end
      end

      describe 'empty state' do
        before do
          user.subscriptions.destroy_all
        end

        it 'returns empty array when user has no subscriptions' do
          get :my_schools
          expect(assigns(:schools)).to be_empty
        end
      end
    end
  end

  describe 'URL processing in school_params' do
    let(:controller) { SchoolsController.new }
    
    before do
      allow(controller).to receive(:params).and_return(ActionController::Parameters.new({
        school: {
          name: 'Test School',
          school_websites_open_school: url_input
        }
      }))
    end
    
    context 'with comma-separated URLs' do
      let(:url_input) { 'https://school1.de, https://school2.de, https://school3.de' }
      
      it 'splits URLs by comma' do
        result = controller.send(:school_params)
        expect(result[:school_websites_open_school]).to eq(['https://school1.de', 'https://school2.de', 'https://school3.de'])
      end
    end
    
    context 'with semicolon-separated URLs' do
      let(:url_input) { 'https://school1.de; https://school2.de; https://school3.de' }
      
      it 'splits URLs by semicolon' do
        result = controller.send(:school_params)
        expect(result[:school_websites_open_school]).to eq(['https://school1.de', 'https://school2.de', 'https://school3.de'])
      end
    end
    
    context 'with newline-separated URLs' do
      let(:url_input) { "https://school1.de\nhttps://school2.de\nhttps://school3.de" }
      
      it 'splits URLs by newline' do
        result = controller.send(:school_params)
        expect(result[:school_websites_open_school]).to eq(['https://school1.de', 'https://school2.de', 'https://school3.de'])
      end
    end
    
    context 'with mixed separators' do
      let(:url_input) { 'https://school1.de, https://school2.de; https://school3.de' }
      
      it 'splits URLs by any separator' do
        result = controller.send(:school_params)
        expect(result[:school_websites_open_school]).to eq(['https://school1.de', 'https://school2.de', 'https://school3.de'])
      end
    end
    
    context 'with whitespace around URLs' do
      let(:url_input) { '  https://school1.de  ,  https://school2.de  ' }
      
      it 'strips whitespace from URLs' do
        result = controller.send(:school_params)
        expect(result[:school_websites_open_school]).to eq(['https://school1.de', 'https://school2.de'])
      end
    end
    
    context 'with empty URLs' do
      let(:url_input) { 'https://school1.de, , https://school2.de' }
      
      it 'removes blank entries' do
        result = controller.send(:school_params)
        expect(result[:school_websites_open_school]).to eq(['https://school1.de', 'https://school2.de'])
      end
    end
    
    context 'with empty input' do
      let(:url_input) { '' }
      
      it 'returns empty array' do
        result = controller.send(:school_params)
        expect(result[:school_websites_open_school]).to eq([])
      end
    end
    
    context 'with nil input' do
      let(:url_input) { nil }
      
      it 'returns empty array' do
        result = controller.send(:school_params)
        expect(result[:school_websites_open_school]).to eq([])
      end
    end
    
    context 'with invalid URLs' do
      let(:url_input) { 'https://valid.com, not-a-url, ftp://invalid.com' }
      
      it 'passes all URLs to model for validation' do
        result = controller.send(:school_params)
        expect(result[:school_websites_open_school]).to eq(['https://valid.com', 'not-a-url', 'ftp://invalid.com'])
      end
    end
    
    context 'with all invalid URLs' do
      let(:url_input) { 'not-a-url, ftp://invalid.com, malformed' }
      
      it 'passes all URLs to model for validation' do
        result = controller.send(:school_params)
        expect(result[:school_websites_open_school]).to eq(['not-a-url', 'ftp://invalid.com', 'malformed'])
      end
    end
  end

  describe 'demand and federal sorting' do
    let!(:school_type) { create(:school_type, name: 'Gymnasium') }
    let!(:school1) { create(:school, name: 'School A', federal: true) }
    let!(:school2) { create(:school, name: 'School B', federal: false) }
    
    before do
      school1.school_types << school_type
      school2.school_types << school_type
    end
    let!(:demand1) { create(:demand_statistic, school: school1, available_spots: 100, first_choices: 50) }
    let!(:demand2) { create(:demand_statistic, school: school2, available_spots: 100, first_choices: 80) }

    it 'sorts by demand ascending' do
      get :index, params: { sort: 'demand_asc' }
      expect(assigns(:schools)).to eq([school1, school2])
    end

    it 'sorts by demand descending' do
      get :index, params: { sort: 'demand_desc' }
      expect(assigns(:schools)).to eq([school2, school1])
    end

    it 'sorts by federal ascending' do
      get :index, params: { sort: 'federal_asc' }
      expect(assigns(:schools)).to eq([school2, school1])
    end

    it 'sorts by federal descending' do
      get :index, params: { sort: 'federal_desc' }
      expect(assigns(:schools)).to eq([school1, school2])
    end
  end
end

