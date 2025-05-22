Sentry.init do |config|
  config.dsn = 'https://190935ff06f36dc6b042fdce7ce2eaee@o4509366581002240.ingest.us.sentry.io/4509366583754752'
  config.breadcrumbs_logger = [:active_support_logger, :http_logger]

  # Add data like request headers and IP for users,
  # see https://docs.sentry.io/platforms/ruby/data-management/data-collected/ for more info
  config.send_default_pii = true
end