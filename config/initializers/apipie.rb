Apipie.configure do |config|
  config.app_name                = 'Incubyte Salary Management API'
  config.api_base_url            = '/api'
  config.doc_base_url            = '/apipie'
  config.api_controllers_matcher = File.join(Rails.root, 'app', 'controllers', '**', '*.rb')
  config.validate                = false
  config.app_info                = 'API for managing employees and salary calculations'
  config.default_version         = 'v1'
end
