class SkipSslForWebSocket
    def initialize(app)
      @app = app
    end
  
    def call(env)
      # Skip SSL enforcement for ActionCable endpoint
      if env["PATH_INFO"] == "/api/v1/cable"
        env["HTTPS"] = "off"
        env["HTTP_X_FORWARDED_PROTO"] = "http"
      end
      @app.call(env)
    end
  end
  
  Rails.application.config.middleware.insert_before ActionDispatch::SSL, SkipSslForWebSocket
  