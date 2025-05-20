Sentry.init do |config|
  config.dsn = ENV["SENTRY_DSN"]  # Set this in your environment variables
  config.breadcrumbs_logger = [:active_support_logger, :http_logger]
  config.traces_sample_rate = 0.5 # Adjust based on how much performance tracing you want
end
