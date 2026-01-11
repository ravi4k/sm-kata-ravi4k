# frozen_string_literal: true

module Middleware
  class ApiKeyAuthenticator
    # Header name for API key
    HEADER_NAME = 'HTTP_X_API_KEY'

    def initialize(app)
      @app = app
    end

    def call(env)
      # Validate API key
      api_key = env[HEADER_NAME]

      if valid_api_key?(api_key)
        @app.call(env)
      else
        unauthorized_response
      end
    end

    private

    def valid_api_key?(api_key)
      return false if api_key.nil? || api_key.empty?

      # Get the valid API key from Rails credentials or environment variable
      valid_key = fetch_api_key
      return false if valid_key.nil? || valid_key.empty?

      # Use secure comparison to prevent timing attacks
      ActiveSupport::SecurityUtils.secure_compare(api_key, valid_key)
    end

    def fetch_api_key
      # Priority: Environment variable > Rails credentials
      ENV.fetch('API_KEY', nil) || Rails.application.credentials.dig(:api_key)
    end

    def unauthorized_response
      [
        401,
        { 'Content-Type' => 'application/json' },
        ['{"error":"Unauthorized"}']
      ]
    end
  end
end
