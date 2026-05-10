# frozen_string_literal: true

Rails.application.routes.draw do
  get 'up' => 'rails/health#show', as: :rails_health_check

  api_version(module: 'V1', header: { name: 'X-Version', value: 'v1' }) do
    namespace :admin do
      resources :authors, only: [:create, :destroy, :index, :update]

      resources :books, only: [:create, :destroy, :show, :update]

      resources :categories, only: [:create, :destroy, :index, :update]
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
    end
  end
end
