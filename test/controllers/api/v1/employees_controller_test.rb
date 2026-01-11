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

      # SHOW tests
      test 'should show employee' do
        get api_v1_employee_url(@employee)
        assert_response :success
      end

      test 'show should return json' do
        get api_v1_employee_url(@employee)
        assert_equal 'application/json; charset=utf-8', @response.content_type
      end

      test 'show should return employee details' do
        get api_v1_employee_url(@employee)
        json_response = JSON.parse(@response.body)
        assert_equal @employee.employee_id, json_response['employee_id']
        assert_equal @employee.full_name, json_response['full_name']
        assert_equal @employee.job_title, json_response['job_title']
        assert_equal @employee.country, json_response['country']
        assert_equal @employee.salary.to_s, json_response['salary']
      end

      test 'show should return not found for non-existent employee' do
        get api_v1_employee_url(employee_id: 'non-existent-id')
        assert_response :not_found
      end

      # CREATE tests
      test 'should create employee with valid attributes' do
        assert_difference('Employee.count', 1) do
          post api_v1_employees_url, params: { employee: @valid_attributes }
        end
        assert_response :created
      end

      test 'create should return json' do
        post api_v1_employees_url, params: { employee: @valid_attributes }
        assert_equal 'application/json; charset=utf-8', @response.content_type
      end

      test 'create should return the created employee' do
        post api_v1_employees_url, params: { employee: @valid_attributes }
        json_response = JSON.parse(@response.body)
        assert_equal @valid_attributes[:full_name], json_response['full_name']
        assert_equal @valid_attributes[:job_title], json_response['job_title']
        assert_equal @valid_attributes[:country], json_response['country']
        assert_equal @valid_attributes[:salary].to_s, json_response['salary']
      end

      test 'should not create employee with invalid attributes' do
        @invalid_attributes = {
          full_name: '',
          job_title: '',
          country: '',
          salary: nil
        }
        assert_no_difference('Employee.count') do
          post api_v1_employees_url, params: { employee: @invalid_attributes }
        end
        assert_response :unprocessable_entity
      end

      test 'create with invalid attributes should return errors' do
        @invalid_attributes = { full_name: '', job_title: '', country: '', salary: nil }
        post api_v1_employees_url, params: { employee: @invalid_attributes }
        json_response = JSON.parse(@response.body)
        assert json_response.key?('errors')
      end

      # UPDATE tests
      test 'should update employee with valid attributes' do
        new_name = Faker::Name.name
        patch api_v1_employee_url(@employee), params: { employee: { full_name: new_name } }
        assert_response :success
        @employee.reload
        assert_equal new_name, @employee.full_name
      end

      test 'update should return json' do
        patch api_v1_employee_url(@employee), params: { employee: { full_name: Faker::Name.name } }
        assert_equal 'application/json; charset=utf-8', @response.content_type
      end

      test 'update should return the updated employee' do
        new_name = Faker::Name.name
        patch api_v1_employee_url(@employee), params: { employee: { full_name: new_name } }
        json_response = JSON.parse(@response.body)
        assert_equal new_name, json_response['full_name']
      end

      test 'should not update employee with invalid attributes' do
        patch api_v1_employee_url(@employee), params: { employee: { full_name: '' } }
        assert_response :unprocessable_entity
        @employee.reload
        assert_not_equal '', @employee.full_name
      end

      test 'update should return not found for non-existent employee' do
        patch api_v1_employee_url(employee_id: 'non-existent-id'), params: { employee: { full_name: Faker::Name.name } }
        assert_response :not_found
      end

      # DESTROY tests
      test 'should destroy employee' do
        assert_difference('Employee.count', -1) do
          delete api_v1_employee_url(@employee)
        end
        assert_response :no_content
      end

      test 'destroy should return not found for non-existent employee' do
        delete api_v1_employee_url(employee_id: 'non-existent-id')
        assert_response :not_found
      end
    end
  end
end
