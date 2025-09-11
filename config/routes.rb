Rails.application.routes.draw do
  root "weather#index"

  mount Rswag::Ui::Engine => '/api-docs'
  mount Rswag::Api::Engine => '/api-docs'
  
  namespace :api do
    namespace :v1 do
      resources :weather, only: [] do
        collection do
          post :search
          get :recent
          get :configuration
          post :by_address
        end
      end

      get "weather/zipcode/:zipcode", to: "weather#by_zipcode"
      get "weather/coordinates/:latitude/:longitude", to: "weather#by_coordinates"
    end
  end

  get "weather", to: "weather#index"
  post "weather", to: "weather#show"
  get "weather/zipcode/:zipcode", to: "weather#show_by_zipcode", as: "weather_by_zipcode"
  get "weather/address", to: "weather#show_by_address", as: "weather_by_address"

  get "up" => "rails/health#show", as: :rails_health_check
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker
  get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
end
