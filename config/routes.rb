require 'sidekiq/web'
Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  mount Sidekiq::Web => '/sidekiq'
  mount ActionCable.server => '/api/v1/cable'

  namespace :api do
    namespace :v1 do
      resources :tickets, only: [:index, :show, :create] do
        collection do
          post :create_message
          get :ticket_issue
        end
        member do
          get :all_messages
        end
      end
      namespace :admin do
        resources :analytics, only: [:index] do
          collection do
            get :revenue_graph
            get :customer_composition_graph
            get :plan_breakdown_graph
            get :top_countries_graph
            get :revenue_by_region_graph
          end
        end

        resources :performance, only: [:index] do
          collection do
            get :personalization_performance_graph
            get :score_breakdown_graph
            get :user_activity_graph
          end
        end

        resource :personalization_instructions, only: [:show, :update]
        resources :tickets, only: [:index, :show, :create, :update] do
          member do
            get :all_messages
          end

          collection do
            get :tickets_status
          end
        end
        resources :customers, only: [:index, :show, :destroy] do
          post 'add_credits', on: :member
          patch "update_discount", on: :member
          get :breakup_graph, on: :collection
        end
      end
      post 'sign_up', to: 'auth#sign_up'
      post 'sign_in', to: 'auth#sign_in'
      post 'resend_verification_email', to: 'auth#resend_verification_email'
      post '/verify_email', to: 'auth#verify_email'
      delete 'logout', to: 'auth#logout'

      post 'forgot_password', to: 'passwords#forgot_password'
      post 'reset_password', to: 'passwords#reset_password'
      post 'check_reset_token', to: 'passwords#check_reset_token'
      post 'change_password', to: 'passwords#change_password'
      
      get 'fetch_all_data', to: 'companies#fetch_all_data'

      resources :companies, only: [:index] do
        collection do
          post 'create', to: 'companies#create'  
          put 'update', to: 'companies#update'   
          get 'show', to: 'companies#show'
        end
      end

      resources :leads, only: [:create, :show, :destroy] do
        collection do
          post :create_bulk_lead
          post :export
          get :lead_headers
          get :apollo_search
        end
        member do
          get :personalization_messages
        end
      end
      
      resources :campaigns, only: [:index, :show, :destroy]
    
      resources :users, only: [:index] do
        collection do
          put 'update', to: 'users#update'
          get 'show', to: 'users#show'
          delete 'remove_profile_image', to: 'users#remove_profile_image'
        end
      end
      resources :user_personalized_messages, only: [:create, :update]
      resources :plans, only: [:index] do
          get :my_plan, on: :collection
      end
      resources :subscriptions, only: [:create, :update, :show] do 
        post :create_intent, on: :collection
        post :cancel, on: :collection
      end
      resources :billing_details, only: [:create, :show]
      get "credits_graph",to: 'subscriptions#credits_graph'
      post '/webhooks/stripe', to: 'webhooks#stripe'
      post 'auth/google', to: 'auth#google'
      post 'auth/microsoft', to: 'auth#microsoft'
      resources :contacts, only: [:create]
      resources :saved_searches, only: [:index, :create, :show, :destroy]
    end
  end
end
