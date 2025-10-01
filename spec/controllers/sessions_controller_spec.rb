require 'rails_helper'

RSpec.describe SessionsController, type: :controller do
  let(:user) { create(:user, email: 'test@example.com', password: 'password123') }

  describe 'GET #new' do
    it 'returns a successful response' do
      get :new
      expect(response).to be_successful
    end
  end

  describe 'POST #create' do
    context 'with valid credentials' do
      it 'sets the session user_id' do
        post :create, params: { email: user.email, password: 'password123' }
        expect(session[:user_id]).to eq(user.id)
      end

      it 'redirects to root path' do
        post :create, params: { email: user.email, password: 'password123' }
        expect(response).to redirect_to(root_path)
      end

      it 'sets a success notice' do
        post :create, params: { email: user.email, password: 'password123' }
        expect(flash[:notice]).to eq('Logged in successfully!')
      end
    end

    context 'with invalid credentials' do
      it 'does not set the session user_id' do
        post :create, params: { email: user.email, password: 'wrongpassword' }
        expect(session[:user_id]).to be_nil
      end

      it 'renders the new template' do
        post :create, params: { email: user.email, password: 'wrongpassword' }
        expect(response).to render_template(:new)
      end

      it 'sets an alert message' do
        post :create, params: { email: user.email, password: 'wrongpassword' }
        expect(flash.now[:alert]).to eq('Invalid email or password')
      end
    end

    context 'with non-existent email' do
      it 'does not set the session user_id' do
        post :create, params: { email: 'nonexistent@example.com', password: 'password123' }
        expect(session[:user_id]).to be_nil
      end

      it 'renders the new template' do
        post :create, params: { email: 'nonexistent@example.com', password: 'password123' }
        expect(response).to render_template(:new)
      end
    end
  end

  describe 'DELETE #destroy' do
    before do
      session[:user_id] = user.id
    end

    it 'clears the session user_id' do
      delete :destroy
      expect(session[:user_id]).to be_nil
    end

    it 'redirects to root path' do
      delete :destroy
      expect(response).to redirect_to(root_path)
    end

    it 'sets a success notice' do
      delete :destroy
      expect(flash[:notice]).to eq('Logged out successfully!')
    end
  end
end


