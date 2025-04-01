Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
  namespace :api do
    namespace :v1 do
      post 'sign_up', to: 'auth#sign_up'
      get '/verify_email', to: 'auth#verify_email'
      post 'sign_in', to: 'auth#sign_in'
      post 'forgot_password', to: 'auth#forgot_password'
      post 'resend_verification_email', to: 'auth#resend_verification_email'
      post 'reset_password', to: 'auth#reset_password'
      post 'check_reset_token', to: 'auth#check_reset_token'
      resources :companies, only: [:create, :update]
    end
  end
end