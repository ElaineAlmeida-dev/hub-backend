Rails.application.routes.draw do
  # API Routes with versioning
  namespace :api do
    namespace :v1 do
      # Authentication routes
      post 'auth/login', to: 'auth#login'
      post 'auth/register', to: 'auth#register'
      post 'auth/logout', to: 'auth#logout'
      post 'auth/forgot-password', to: 'auth#forgot_password'
      post 'auth/reset-password', to: 'auth#reset_password'
      get 'auth/me', to: 'auth#me'
      put 'auth/me', to: 'auth#update_profile'
      put 'auth/change-password', to: 'auth#change_password'

      # User management routes
      resources :users do
        member do
          put :activate
          put :deactivate
        end
        collection do
          get :search
          get :stats
          get :list_public
        end
      end

      # Admin routes
      namespace :admin do
        resources :users, only: [:index, :show, :update, :destroy] do
          member do
            put :activate
            put :deactivate
            put :promote
            put :demote
          end
        end
        
        resources :dashboard, only: [:index] do
          collection do
            get :stats
            get :recent_activity
          end
        end
      end

      # Health check
      get 'health', to: 'health#check'
    end
  end

  # Legacy routes (deprecated)
  resources :users, only: [:index, :show]

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check
  
  # Favicon route to avoid 404 errors
  get "favicon.ico", to: proc { [204, {}, []] }

  # API Documentation (commented out for now)
  # mount Rswag::Ui::Engine => '/api-docs'
  # mount Rswag::Api::Engine => '/api-docs'

  # Root route
  root 'api/v1/health#check'
end
