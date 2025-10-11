require 'rails_helper'

RSpec.describe 'Routes', type: :routing do
  describe 'schools routes' do
    it 'routes to schools#index' do
      expect(get: '/schools').to route_to('schools#index')
    end

    it 'routes to schools#show' do
      expect(get: '/schools/1').to route_to('schools#show', id: '1')
    end

    it 'routes to schools#new' do
      expect(get: '/schools/new').to route_to('schools#new')
    end

    it 'routes to schools#create' do
      expect(post: '/schools').to route_to('schools#create')
    end

    it 'routes to schools#edit' do
      expect(get: '/schools/1/edit').to route_to('schools#edit', id: '1')
    end

    it 'routes to schools#update' do
      expect(patch: '/schools/1').to route_to('schools#update', id: '1')
    end

    it 'routes to schools#destroy' do
      expect(delete: '/schools/1').to route_to('schools#destroy', id: '1')
    end

    it 'routes to schools#subscribe' do
      expect(post: '/schools/1/subscribe').to route_to('schools#subscribe', id: '1')
    end

    it 'routes to schools#unsubscribe' do
      expect(delete: '/schools/1/unsubscribe').to route_to('schools#unsubscribe', id: '1')
    end

    it 'routes to schools#my_schools' do
      expect(get: '/my_schools').to route_to('schools#my_schools')
    end
  end

  describe 'session routes' do
    it 'routes to sessions#new' do
      expect(get: '/login').to route_to('sessions#new')
    end

    it 'routes to sessions#create' do
      expect(post: '/login').to route_to('sessions#create')
    end

    it 'routes to sessions#destroy' do
      expect(delete: '/logout').to route_to('sessions#destroy')
    end
  end

  describe 'user routes' do
    it 'routes to users#new' do
      expect(get: '/signup').to route_to('users#new')
    end

    it 'routes to users#create' do
      expect(post: '/signup').to route_to('users#create')
    end

    it 'routes to users#create via standard path' do
      expect(post: '/users').to route_to('users#create')
    end

    it 'routes to users#show' do
      expect(get: '/users/1').to route_to('users#show', id: '1')
    end
  end

  describe 'home routes' do
    it 'routes root to home#index' do
      expect(get: '/').to route_to('home#index')
    end
  end
end

