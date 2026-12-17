# frozen_string_literal: true

# Author: Jacob Sanchez
# Application routes definition including specific role logins, onboarding,
# and complete administrative controls (users, passwords, shelters).
Rails.application.routes.draw do
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get 'up' => 'rails/health#show', as: :rails_health_check

  # User registration (public onboarding strictly creates adopter users)
  get 'register', to: 'users#new', as: :register
  post 'register', to: 'users#create'
  get 'signup', to: 'users#new', as: :signup
  post 'signup', to: 'users#create'

  # Specific Login Portals
  get 'login/admin', to: 'sessions#login_admin', as: :admin_login
  get 'login/shelter_staff', to: 'sessions#login_shelter_staff', as: :shelter_staff_login
  get 'login/adoptee', to: 'sessions#login_adoptee', as: :adoptee_login

  # Unified Session Management (login / logout)
  get 'login', to: 'sessions#new', as: :login
  get 'login', to: 'sessions#new', as: :new_session
  post 'login', to: 'sessions#create'
  delete 'logout', to: 'sessions#destroy', as: :logout

  # Protected role-based dashboard route
  get 'dashboard', to: 'home#dashboard', as: :dashboard

  resources :passwords, only: %i[new create]
  # Shelter staff interface for creating, updating passwords for, and removing adopters in their shelter
  namespace :shelter_staff do
    resources :users, only: %i[new create destroy] do
      member do
        get :password, to: 'users#edit_password'
        patch :password, to: 'users#update_password'
      end
    end
  end

  # Shelter admin interface for managing staff members and associated adopters in their shelter
  namespace :shelter_admin do
    resources :users, only: %i[new create destroy] do
      member do
        get :password, to: 'users#edit_password'
        patch :password, to: 'users#update_password'
      end
    end
  end

  # Admin interface for user creation, password management, and shelter operations
  namespace :admin do
    get 'dashboard', to: 'dashboard#index', as: :dashboard
    resource :password, only: %i[edit update]
    resources :users, only: %i[index new create destroy] do
      member do
        get :password, to: 'users#edit_password'
        patch :password, to: 'users#update_password'
        get :shelters, to: 'users#edit_shelters'
        patch :shelters, to: 'users#update_shelters'
      end
    end
    resources :shelters, only: %i[index new create destroy]
  end

  # Root route
  root 'home#index'

  get 'shelter/dashboard', to: 'dashboards#show', as: :shelter_dashboard

  resources :adoption_applications, only: %i[index show new create update] do
    patch :update_status, on: :member
  end
  # resources :pets, only: %i[index show]
  resources :pets, only: %i[index show new create edit update destroy] do
    resources :favorites, only: :create
  end
  get 'favorites', to: 'favorites#index', as: :favorites
  resources :adoption_applications, only: %i[index show new create update]
end
