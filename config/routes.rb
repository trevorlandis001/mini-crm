Rails.application.routes.draw do
  devise_for :users

  get "up" => "rails/health#show", as: :rails_health_check
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest"       => "rails/pwa#manifest",       as: :pwa_manifest

  resources :contacts do
    resources :sales,   shallow: true
    resources :budgets, shallow: true
  end

  resource :report, only: :show

  root "home#index"
end
