# frozen_string_literal: true

Rails.application.routes.draw do
  get 'up' => 'rails/health#show', as: :rails_health_check

  api_version(module: 'V1', header: { name: 'X-Version', value: 'v1' }) do
    namespace :admin do
      devise_for(
        :admin_users,
        singular: :admin_user,
        controllers: { sessions: 'v1/admin/sessions' },
        skip: [:registrations, :sessions]
      )

      devise_scope :admin_user do
        post '/sign_in', to: 'sessions#create'
        delete '/sign_out', to: 'sessions#destroy'
      end

      resources :authors, only: [:create, :destroy, :index, :update]

      resources :books, only: [:create, :destroy, :index, :show, :update] do
        resource :cover, only: [:update], controller: 'book_covers'

        resources :book_copies, only: [:create] do
          member do
            patch :discard
          end
        end
      end

      resources :categories, only: [:create, :destroy, :index, :update]

      resources :readers, only: [:create] do
        member do
          patch :deactivate
        end
      end

      resources :loans, only: [:create, :index] do
        member do
          patch :return
        end
      end
    end

    namespace :reader do
      devise_for(
        :reader_users,
        singular: :reader_user,
        controllers: { sessions: 'v1/reader/sessions', registrations: 'v1/reader/registrations' },
        skip: [:registrations, :sessions]
      )

      devise_scope :reader_user do
        post '/sign_up', to: 'registrations#create'
        post '/sign_in', to: 'sessions#create'
        delete '/sign_out', to: 'sessions#destroy'
      end

      resources :books, only: [:index]

      resources :loans, only: [:index]

      resource :preferences, only: [:update]
    end
  end
end
