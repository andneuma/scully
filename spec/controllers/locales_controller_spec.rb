require 'rails_helper'

RSpec.describe LocalesController, type: :controller do
  describe 'GET #update' do
    it 'changes locale to German' do
      get :update, params: { locale: 'de' }
      
      expect(response).to have_http_status(:redirect)
      expect(session[:locale]).to eq('de')
    end

    it 'changes locale to English' do
      get :update, params: { locale: 'en' }
      
      expect(response).to have_http_status(:redirect)
      expect(session[:locale]).to eq('en')
    end

    it 'redirects back with alert for invalid locale' do
      get :update, params: { locale: 'invalid' }
      
      expect(response).to have_http_status(:redirect)
      expect(flash[:alert]).to be_present
    end

    it 'redirects back to previous page' do
      request.env['HTTP_REFERER'] = schools_path
      get :update, params: { locale: 'en' }
      
      expect(response).to redirect_to(schools_path)
    end
  end
end
