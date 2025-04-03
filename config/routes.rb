Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      # Auth-related routes
      post 'sign_up', to: 'auth#sign_up'
      get '/verify_email', to: 'auth#verify_email'
      post 'sign_in', to: 'auth#sign_in'
      post 'resend_verification_email', to: 'auth#resend_verification_email'
      post 'verify_email', to: 'auth#verify_email'

      # Password-related routes
      post 'forgot_password', to: 'passwords#forgot_password'
      post 'reset_password', to: 'passwords#reset_password'
      post 'check_reset_token', to: 'passwords#check_reset_token'

      resources :companies, only: [:create, :update, :show] do
        member do
          get :edit
        end
      end
      post 'check_reset_token', to: 'passwords#check_reset_token'
      get 'fetch_all_data', to: 'companies#fetch_all_data'
    end
  end
end
