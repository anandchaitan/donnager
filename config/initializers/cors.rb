Rails.application.config.middleware.insert_before 0, Rack::Cors do
    allow do
      origins 'https://90e6-103-9-14-232.ngrok-free.app/', 'http://localhost:3000'  # Replace with your actual ngrok URL
  
      resource '*',
        headers: :any,
        expose: ['Authorization'],  # Allows JWT tokens in headers
        methods: [:get, :post, :put, :patch, :delete, :options, :head]
    end
  end
  