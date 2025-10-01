require 'rails_helper'

RSpec.describe UsersController, type: :controller do
  describe 'GET #new' do
    it 'returns a successful response' do
      get :new
      expect(response).to be_successful
    end

    it 'assigns a new user to @user' do
      get :new
      expect(assigns(:user)).to be_a_new(User)
    end
  end

  describe 'POST #create' do
    context 'with valid attributes' do
      let(:valid_attributes) do
        {
          name: 'Test User',
          email: 'test@example.com',
          password: 'password123',
          password_confirmation: 'password123'
        }
      end

      it 'creates a new user' do
        expect {
          post :create, params: { user: valid_attributes }
        }.to change(User, :count).by(1)
      end

      it 'logs in the user automatically' do
        post :create, params: { user: valid_attributes }
        expect(session[:user_id]).to eq(User.last.id)
      end

      it 'redirects to root path' do
        post :create, params: { user: valid_attributes }
        expect(response).to redirect_to(root_path)
      end

      it 'sets a success notice' do
        post :create, params: { user: valid_attributes }
        expect(flash[:notice]).to eq('Account created successfully!')
      end
    end

    context 'with invalid attributes' do
      let(:invalid_attributes) do
        {
          name: '',
          email: 'invalid-email',
          password: 'password123',
          password_confirmation: 'different'
        }
      end

      it 'does not create a new user' do
        expect {
          post :create, params: { user: invalid_attributes }
        }.not_to change(User, :count)
      end

      it 'does not log in any user' do
        post :create, params: { user: invalid_attributes }
        expect(session[:user_id]).to be_nil
      end

      it 'renders the new template' do
        post :create, params: { user: invalid_attributes }
        expect(response).to render_template(:new)
      end
    end
  end

  describe 'GET #show' do
    let(:user) { create(:user) }

    context 'when user is logged in' do
      before { login_user(user) }

      it 'returns a successful response' do
        get :show, params: { id: user.id }
        expect(response).to be_successful
      end

      it 'assigns the current user to @user' do
        get :show, params: { id: user.id }
        expect(assigns(:user)).to eq(user)
      end

      it 'assigns subscribed schools' do
        school = create(:school)
        user.subscribe_to(school)
        get :show, params: { id: user.id }
        expect(assigns(:subscribed_schools)).to include(school)
      end
    end

    context 'when user is not logged in' do
      it 'redirects to login page' do
        get :show, params: { id: user.id }
        expect(response).to redirect_to(login_path)
      end
    end
  end
end


