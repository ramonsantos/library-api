# frozen_string_literal: true

Rails.application.routes.draw do
  get 'up' => 'rails/health#show', as: :rails_health_check

  api_version(module: 'V1', header: { name: 'X-Version', value: 'v1' }) do
    namespace :admin do
      resources :authors, only: [:create, :destroy, :index, :update]

      resources :books, only: [:create, :destroy, :show, :update]

      resources :categories, only: [:create, :destroy, :index, :update]
    end
  end
end
