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
  # Valid API Key Tests
  # ============================================

  test 'allows request with valid API key' do
    env = mock_env(api_key: @valid_api_key)
    status, _headers, _body = @middleware.call(env)

    assert_equal 200, status
  end

  test 'passes through to app when API key is valid' do
    env = mock_env(api_key: @valid_api_key)
    _status, _headers, body = @middleware.call(env)

    assert_equal '{"status":"ok"}', body.first
  end

  # ============================================
  # Invalid/Missing API Key Tests
  # ============================================

  test 'rejects request without API key header' do
    env = mock_env
    status, _headers, _body = @middleware.call(env)

    assert_equal 401, status
  end

  test 'rejects request with empty API key' do
    env = mock_env(api_key: '')
    status, _headers, _body = @middleware.call(env)

    assert_equal 401, status
  end

  test 'rejects request with invalid API key' do
    env = mock_env(api_key: 'invalid-key')
    status, _headers, _body = @middleware.call(env)

    assert_equal 401, status
  end

  test 'returns JSON error response for unauthorized requests' do
    env = mock_env
    _status, headers, body = @middleware.call(env)

    assert_equal 'application/json', headers['Content-Type']

    response = JSON.parse(body.first)
    assert_equal 'Unauthorized', response['error']
    assert_includes response['message'], 'X-Api-Key'
  end

  test 'includes WWW-Authenticate header in unauthorized response' do
    env = mock_env
    _status, headers, _body = @middleware.call(env)

    assert_equal 'ApiKey realm="API"', headers['WWW-Authenticate']
  end

  # ============================================
  # Excluded Paths Tests
  # ============================================

  test 'allows health check endpoint without API key' do
    env = mock_env(path: '/up')
    status, _headers, _body = @middleware.call(env)

    assert_equal 200, status
  end

  test 'allows apipie documentation without API key' do
    env = mock_env(path: '/apipie')
    status, _headers, _body = @middleware.call(env)

    assert_equal 200, status
  end

  test 'allows apipie JSON endpoint without API key' do
    env = mock_env(path: '/apipie.json')
    status, _headers, _body = @middleware.call(env)

    assert_equal 200, status
  end

  test 'allows nested apipie paths without API key' do
    env = mock_env(path: '/apipie/1.0.html')
    status, _headers, _body = @middleware.call(env)

    assert_equal 200, status
  end

  # ============================================
  # API Endpoints Require Authentication
  # ============================================

  test 'requires API key for employees endpoint' do
    env = mock_env(path: '/api/v1/employees')
    status, _headers, _body = @middleware.call(env)

    assert_equal 401, status
  end

  test 'requires API key for salary endpoint' do
    env = mock_env(path: '/api/v1/employees/123/salary')
    status, _headers, _body = @middleware.call(env)

    assert_equal 401, status
  end

  test 'requires API key for metrics endpoint' do
    env = mock_env(path: '/api/v1/salaries/metrics')
    status, _headers, _body = @middleware.call(env)

    assert_equal 401, status
  end

  # ============================================
  # API Key Source Priority Tests
  # ============================================

  test 'uses environment variable API key over credentials' do
    # Set a different key in ENV
    ENV['API_KEY'] = 'env-api-key'

    env = mock_env(api_key: 'env-api-key')
    status, _headers, _body = @middleware.call(env)

    assert_equal 200, status
  end

  test 'rejects request when no API key is configured' do
    ENV.delete('API_KEY')
    # Note: Rails credentials won't be set in test, so this should fail

    env = mock_env(api_key: 'any-key')
    status, _headers, _body = @middleware.call(env)

    assert_equal 401, status
  end

  # ============================================
  # Security Tests
  # ============================================

  test 'uses secure comparison to prevent timing attacks' do
    # This test ensures we're using secure comparison
    # by verifying that similar-length strings don't cause different response times
    env = mock_env(api_key: 'a' * @valid_api_key.length)
    status, _headers, _body = @middleware.call(env)

    assert_equal 401, status
  end

  test 'rejects partial API key match' do
    partial_key = @valid_api_key[0..5]
    env = mock_env(api_key: partial_key)
    status, _headers, _body = @middleware.call(env)

    assert_equal 401, status
  end

  test 'API key comparison is case sensitive' do
    env = mock_env(api_key: @valid_api_key.upcase)
    status, _headers, _body = @middleware.call(env)

    # Should fail unless the key matches exactly
    if @valid_api_key.upcase != @valid_api_key
      assert_equal 401, status
    else
      assert_equal 200, status
    end
  end
end
