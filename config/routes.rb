Rails.application.routes.draw do
  mount Rswag::Api::Engine => "/api-docs"
  mount Rswag::Ui::Engine => "/api-docs"

  namespace :api do
    namespace :v1 do
      resources :users, only: %i[create]
      post "auth/token", to: "auth_tokens#create"

      resources :tasks do
        member do
          patch :status
        end

        post "tags/:tag_id", to: "task_tags#create"
        delete "tags/:tag_id", to: "task_tags#destroy"
      end

      resources :tags, only: %i[index]

      resources :task_events, only: %i[index show update] do
        member do
          patch :status
        end
      end
    end
  end

  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
