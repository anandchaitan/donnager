require "active_support/core_ext/integer/time"

Rails.application.configure do

  config.enable_reloading = false
  config.eager_load = true
  config.consider_all_requests_local = false
  config.require_master_key = true
  config.active_storage.service = :local
  config.force_ssl = true
  config.logger = ActiveSupport::Logger.new(Rails.root.join("log/production.log"), 'daily')
  .tap  { |logger| logger.formatter = ::Logger::Formatter.new }
  .then { |logger| ActiveSupport::TaggedLogging.new(logger) }
  config.log_tags = [ :request_id ]
  config.log_level = ENV.fetch("RAILS_LOG_LEVEL", "info")
  config.action_mailer.perform_caching = false
  config.i18n.fallbacks = true
  config.active_support.report_deprecations = false
  config.active_record.dump_schema_after_migration = false
  config.active_record.attributes_for_inspect = [ :id ]
  config.cache_classes = true


  Rails.application.routes.default_url_options[:host] = 'http://api.donnager.ai'

  config.active_storage.service = :amazon


  config.hosts << "api.donnager.ai"

  config.action_mailer.smtp_settings = {
    address:              ENV["SMTP_ADDRESS"],
    port:                 ENV["SMTP_PORT"],
    domain:               ENV["SMTP_DOMAIN"],
    user_name:            ENV["SMTP_USERNAME"],
    password:             ENV["SMTP_PASSWORD"],
    authentication:       'plain',
    enable_starttls_auto: true
  }
  
  config.action_cable.url = "wss://api.donnager.ai/api/v1/cable"

  config.action_cable.allowed_request_origins = [
    "https://api.donnager.ai",
    "https://app.donnager.ai"
  ]
 

end
