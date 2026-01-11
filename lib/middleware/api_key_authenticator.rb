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

      if api_key.nil? || api_key.empty?
        unauthorized_response
      else
        @app.call(env)
      end
    end

    private

    def unauthorized_response
      [
        401,
        { 'Content-Type' => 'application/json' },
        ['{"error":"Unauthorized"}']
      ]
    end
  end
end
