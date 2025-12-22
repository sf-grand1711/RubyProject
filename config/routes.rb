Rails.application.routes.draw do
  get "/signup", to: "users#new", as: :signup
  post "/signup", to: "users#create"

  get "/login", to: "sessions#new", as: :login
  post "/login", to: "sessions#create"

  delete "/logout", to: "sessions#destroy", as: :logout

  get "/ads", to: "ads#index", as: :ads
  get "/ads/new", to: "ads#new", as: :new_ad
  post "/ads", to: "ads#create"
  get "/ads/:id", to: "ads#show", as: :ad
  get "/ads/:id/edit", to: "ads#edit", as: :edit_ad
  patch "/ads/:id", to: "ads#update"
  delete "/ads/:id", to: "ads#destroy", as: :delete_ad

  get "/my_ads", to: "ads#my_ads", as: :my_ads

  get "moderate", to: "admin/ads#index", as: :moderate
  get "moderate/:id", to: "admin/ads#show", as: :moderate_ad
  post "moderate/:id/approve", to: "admin/ads#approve", as: :approve_moderate_ad
  post "moderate/:id/reject", to: "admin/ads#reject", as: :reject_moderate_ad

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "home#index"
end
