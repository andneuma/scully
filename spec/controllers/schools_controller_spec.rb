require 'rails_helper'

RSpec.describe SchoolsController, type: :controller do
  let(:user) { create(:user) }
  let(:school) { create(:school) }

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
            website: 'https://example.com'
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
      it 'redirects to login page' do
        get :edit, params: { id: school.id }
        expect(response).to redirect_to(login_path)
      end
    end
  end

  describe 'PATCH #update' do
    context 'when user is logged in' do
      before { login_user(user) }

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
      end
    end

    context 'when user is not logged in' do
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
      it 'redirects to login page' do
        delete :unsubscribe, params: { id: school.id }
        expect(response).to redirect_to(login_path)
      end
    end
  end
end

