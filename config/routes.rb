# frozen_string_literal: true

Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/*
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  resources :transactions, only: [:index, :create, :edit, :update, :destroy]
  resources :categories, only: [:index, :create, :edit, :update, :destroy]
  resources :projections, only: [:index, :create, :edit, :update, :destroy]

  get "settings", to: "projections#settings", as: :settings
  patch "settings", to: "projections#update_settings"

  root "dashboard#index"
end
