Rails.application.routes.draw do
  root "home#index"

  # School management
  resources :schools, only: [:index, :show, :new, :create, :edit, :update, :destroy] do
    member do
      post :subscribe
      delete :unsubscribe
    end
    resources :comments, only: [:create, :destroy] do
      member do
        post :vote
        delete :unvote
      end
    end
    resources :personal_notes, except: [:index]
  end
  
  # My schools (subscribed schools)
  get '/my_schools', to: 'schools#my_schools'

  # School type management
  resources :school_types

  # User authentication and management
  resources :users, only: [:new, :create, :show, :update]
  resources :sessions, only: [:new, :create, :destroy]

  # Tag autocomplete
  get '/tags/autocomplete', to: 'tags#autocomplete'
  
  # Language switching
  get '/locale', to: 'locales#update'

  # Authentication routes
  get '/login', to: 'sessions#new'
  post '/login', to: 'sessions#create'
  delete '/logout', to: 'sessions#destroy'
  get '/signup', to: 'users#new'
  post '/signup', to: 'users#create'

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
end
