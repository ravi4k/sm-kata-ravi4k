# frozen_string_literal: true

require 'test_helper'
require 'middleware/api_key_authenticator'

class ApiKeyAuthenticatorTest < ActiveSupport::TestCase
  def setup
    @app = ->(env) { [200, { 'Content-Type' => 'application/json' }, ['{"status":"ok"}']] }
    @middleware = Middleware::ApiKeyAuthenticator.new(@app)
    @valid_api_key = 'test-api-key-12345'
    ENV['API_KEY'] = @valid_api_key
  end

  def teardown
    ENV.delete('API_KEY')
  end

  # Helper to create a mock Rack environment
  def mock_env(path: '/api/v1/employees', api_key: nil)
    env = Rack::MockRequest.env_for(path)
    env['HTTP_X_API_KEY'] = api_key if api_key
    env
  end

  # ============================================
  # Invalid/Missing API Key Tests
  # ============================================

  test 'rejects request without API key header' do
    env = mock_env
    status, _headers, _body = @middleware.call(env)

    assert_equal 401, status
  end
end
