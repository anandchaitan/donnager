Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins '*'  # Use string format here

    resource '*',
      headers: :any,
      expose: ['Authorization'],  # Allows JWT tokens in headers
      methods: [:get, :post, :put, :patch, :delete, :options, :head]
  end
end
