Rails.application.routes.draw do
  devise_for :users

  get "styleguide", to: "styleguides#show"

  resources :sla_badges, only: :index

  resources :tickets, only: [] do
    resources :comments, only: :create
  end

  namespace :customer do
    resources :tickets, only: %i[index show new create] do
      resource :reopening, only: :create
    end
  end

  namespace :agent do
    root "dashboards#show"
    resources :counters, only: :show
    resources :columns, only: :show
    resources :tickets, only: %i[index show] do
      resource :assignment, only: :create
      resource :status, only: :update
    end
  end
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "home#show"
end
