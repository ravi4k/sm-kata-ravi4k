ENV['RAILS_ENV'] ||= 'test'

# Set a test API key for all tests
ENV['API_KEY'] = 'test-api-key-12345'

require_relative '../config/environment'
require 'rails/test_help'
require 'faker'

module ActiveSupport
  class TestCase
    # Run tests in parallel with specified workers
    parallelize(workers: :number_of_processors)

    # Ensure API key is set in each parallel worker
    parallelize_setup do |worker|
      ENV['API_KEY'] = 'test-api-key-12345'
    end

    # Setup all fixtures in test/fixtures/*.yml for all tests in alphabetical order.
    fixtures :all

    # Add more helper methods to be used by all tests here...
  end
end

# Helper module for API authentication in integration tests
# Uses prepend to properly override HTTP methods and call super
module ApiAuthenticationHelper
  extend ActiveSupport::Concern

  # Default API key for tests (matches ENV['API_KEY'] set above)
  TEST_API_KEY = 'test-api-key-12345'

  included do
    setup do
      ENV['API_KEY'] = TEST_API_KEY
    end
  end

  # Returns headers hash with API key authentication
  def api_headers
    { 'X-Api-Key' => TEST_API_KEY }
  end

  # Override HTTP methods to automatically include API key headers
  def get(path, **args)
    args[:headers] = api_headers.merge(args[:headers] || {})
    super
  end

  def post(path, **args)
    args[:headers] = api_headers.merge(args[:headers] || {})
    super
  end

  def patch(path, **args)
    args[:headers] = api_headers.merge(args[:headers] || {})
    super
  end

  def put(path, **args)
    args[:headers] = api_headers.merge(args[:headers] || {})
    super
  end

  def delete(path, **args)
    args[:headers] = api_headers.merge(args[:headers] || {})
    super
  end

  def head(path, **args)
    args[:headers] = api_headers.merge(args[:headers] || {})
    super
  end
end

# Prepend the helper to all integration tests to override HTTP methods
class ActionDispatch::IntegrationTest
  prepend ApiAuthenticationHelper
end
