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
 
      post '/wizard/step1', to: 'wizard#step1'
      post '/wizard/step2', to: 'wizard#step2'
      post '/wizard/step3', to: 'wizard#step3'
      post '/wizard/step4', to: 'wizard#step4'
      get '/wizard/current_step', to: 'wizard#current_step'    
    end
  end

end
