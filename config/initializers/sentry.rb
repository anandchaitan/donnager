Sentry.init do |config|
  config.dsn = 'https://10b4ecae63761eb2b0de5622079dbf0a@o4509366581002240.ingest.us.sentry.io/4509366595682304'
  config.breadcrumbs_logger = [:active_support_logger, :http_logger]

  # Add data like request headers and IP for users,
  # see https://docs.sentry.io/platforms/ruby/data-management/data-collected/ for more info
  config.send_default_pii = true
end