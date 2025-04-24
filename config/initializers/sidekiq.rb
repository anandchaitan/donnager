Sidekiq.configure_server do |config|
  config.redis = { url: 'redis://44.218.138.239:6379/0' }
end

Sidekiq.configure_client do |config|
  config.redis = { url: 'redis://44.218.138.239:6379/0' }
end
