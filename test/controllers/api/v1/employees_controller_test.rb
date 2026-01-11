require 'test_helper'

module Api
  module V1
    class EmployeesControllerTest < ActionDispatch::IntegrationTest
      setup do
        @employee = Employee.create!(
          full_name: Faker::Name.name,
          job_title: Faker::Job.title,
          country: Faker::Address.country,
          salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
        )
        @valid_attributes = {
          full_name: Faker::Name.name,
          job_title: Faker::Job.title,
          country: Faker::Address.country,
          salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
        }
      end

      # INDEX tests
      test 'should get index' do
        get api_v1_employees_url
        assert_response :success
      end

      test 'index should return json' do
        get api_v1_employees_url
        assert_equal 'application/json; charset=utf-8', @response.content_type
      end

      test 'index should return list of employees with pagination' do
        get api_v1_employees_url
        json_response = JSON.parse(@response.body)
        assert json_response.key?('employees')
        assert json_response.key?('meta')
        assert_instance_of Array, json_response['employees']
        assert_not_empty json_response['employees']
      end

      test 'index should include pagination metadata' do
        get api_v1_employees_url
        json_response = JSON.parse(@response.body)
        meta = json_response['meta']
        assert meta.key?('current_page')
        assert meta.key?('per_page')
        assert meta.key?('total_count')
        assert meta.key?('total_pages')
      end
    end
  end
end
