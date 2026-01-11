require 'test_helper'

module Api
  module V1
    class EmployeesControllerTest < ActionDispatch::IntegrationTest
      setup do
        @country = Country.create!(code: 'IN', name: 'India', tds_rate: 10.0)
        @country2 = Country.create!(code: 'US', name: 'United States', tds_rate: 12.0)
        @employee = Employee.create!(
          full_name: Faker::Name.name,
          job_title: Faker::Job.title,
          country: @country,
          salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
        )
        @model_attributes = {
          full_name: Faker::Name.name,
          job_title: Faker::Job.title,
          country: @country,
          salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
        }
        @valid_attributes = {
          full_name: Faker::Name.name,
          job_title: Faker::Job.title,
          country_code: @country.code,
          salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
        }
        @invalid_attributes = {
          full_name: '',
          job_title: '',
          country_code: nil,
          salary: nil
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

      test 'index should support pagination parameters' do
        5.times { Employee.create!(@model_attributes) }

        get api_v1_employees_url, params: { page: 1, per_page: 2 }
        json_response = JSON.parse(@response.body)
        assert_equal 2, json_response['employees'].length
        assert_equal 1, json_response['meta']['current_page']
        assert_equal 2, json_response['meta']['per_page']
      end

      test 'index should filter by country name' do
        Employee.create!(@model_attributes.merge(country: @country2))
        get api_v1_employees_url, params: { filters: { country: 'United States' } }
        json_response = JSON.parse(@response.body)
        json_response['employees'].each do |emp|
          assert_equal emp['country']['name'], 'United States'
        end
      end

      test 'index should filter by name' do
        Employee.create!(@model_attributes.merge(full_name: 'SearchableName Person'))
        get api_v1_employees_url, params: { filters: { name: 'SearchableName' } }
        json_response = JSON.parse(@response.body)
        assert json_response['employees'].any? { |emp| emp['full_name'].include?('SearchableName') }
      end

      test 'index should filter by salary range' do
        Employee.create!(@model_attributes.merge(salary: 75_000))
        get api_v1_employees_url, params: { filters: { min_salary: 70_000, max_salary: 80_000 } }
        json_response = JSON.parse(@response.body)
        json_response['employees'].each do |emp|
          salary = emp['salary'].to_f
          assert salary >= 70_000 && salary <= 80_000
        end
      end

      test 'index should support sorting by name' do
        get api_v1_employees_url, params: { sort: 'name', order: 'asc' }
        assert_response :success
      end

      test 'index should support sorting by salary' do
        get api_v1_employees_url, params: { sort: 'salary', order: 'desc' }
        assert_response :success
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
        assert_equal @employee.country.name, json_response['country']['name']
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
        assert_equal @country.name, json_response['country']['name']
        assert_equal @valid_attributes[:salary].to_s, json_response['salary']
      end

      test 'should not create employee with invalid attributes' do
        assert_no_difference('Employee.count') do
          post api_v1_employees_url, params: { employee: @invalid_attributes }
        end
        assert_response :unprocessable_entity
      end

      test 'create with invalid attributes should return errors' do
        post api_v1_employees_url, params: { employee: @invalid_attributes }
        json_response = JSON.parse(@response.body)
        assert json_response.key?('errors')
      end

      test 'should not create employee without full_name' do
        invalid_attrs = @valid_attributes.merge(full_name: '')
        assert_no_difference('Employee.count') do
          post api_v1_employees_url, params: { employee: invalid_attrs }
        end
        assert_response :unprocessable_entity
      end

      test 'should not create employee without job_title' do
        invalid_attrs = @valid_attributes.merge(job_title: '')
        assert_no_difference('Employee.count') do
          post api_v1_employees_url, params: { employee: invalid_attrs }
        end
        assert_response :unprocessable_entity
      end

      test 'should not create employee without country' do
        invalid_attrs = @valid_attributes.merge(country_code: nil)
        assert_no_difference('Employee.count') do
          post api_v1_employees_url, params: { employee: invalid_attrs }
        end
        assert_response :unprocessable_entity
      end

      test 'should not create employee without salary' do
        invalid_attrs = @valid_attributes.merge(salary: nil)
        assert_no_difference('Employee.count') do
          post api_v1_employees_url, params: { employee: invalid_attrs }
        end
        assert_response :unprocessable_entity
      end

      test 'should not create employee with non-positive salary' do
        invalid_attrs = @valid_attributes.merge(salary: 0)
        assert_no_difference('Employee.count') do
          post api_v1_employees_url, params: { employee: invalid_attrs }
        end
        assert_response :unprocessable_entity
      end

      test 'should not create employee with negative salary' do
        invalid_attrs = @valid_attributes.merge(salary: -1000)
        assert_no_difference('Employee.count') do
          post api_v1_employees_url, params: { employee: invalid_attrs }
        end
        assert_response :unprocessable_entity
      end

      test 'should not create employee with duplicate employee_id' do
        invalid_attrs = @valid_attributes.merge(employee_id: @employee.employee_id)
        assert_no_difference('Employee.count') do
          post api_v1_employees_url, params: { employee: invalid_attrs }
        end
        assert_response :unprocessable_entity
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

      test 'should update employee country' do
        patch api_v1_employee_url(@employee), params: { employee: { country_code: @country2.code } }
        assert_response :success
        json_response = JSON.parse(@response.body)
        assert_equal 'United States', json_response['country']['name']
      end

      test 'should not update employee with invalid attributes' do
        patch api_v1_employee_url(@employee), params: { employee: { full_name: '' } }
        assert_response :unprocessable_entity
        @employee.reload
        assert_not_equal '', @employee.full_name
      end

      test 'update with invalid attributes should return errors' do
        patch api_v1_employee_url(@employee), params: { employee: { full_name: '' } }
        json_response = JSON.parse(@response.body)
        assert json_response.key?('errors')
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

      # Email tests
      test 'should create employee with email' do
        attrs_with_email = @valid_attributes.merge(email: 'test@example.com')
        post api_v1_employees_url, params: { employee: attrs_with_email }
        assert_response :created
        json_response = JSON.parse(@response.body)
        assert_equal 'test@example.com', json_response['email']
      end

      test 'should not create employee with invalid email' do
        attrs_with_invalid_email = @valid_attributes.merge(email: 'invalid-email')
        post api_v1_employees_url, params: { employee: attrs_with_invalid_email }
        assert_response :unprocessable_entity
      end

      test 'should update employee email' do
        patch api_v1_employee_url(@employee), params: { employee: { email: 'updated@example.com' } }
        assert_response :success
        @employee.reload
        assert_equal 'updated@example.com', @employee.email
      end

      # Validation boundary tests
      test 'should not create employee with name too short' do
        attrs = @valid_attributes.merge(full_name: 'A')
        post api_v1_employees_url, params: { employee: attrs }
        assert_response :unprocessable_entity
      end

      test 'should not create employee with name too long' do
        attrs = @valid_attributes.merge(full_name: 'A' * 101)
        post api_v1_employees_url, params: { employee: attrs }
        assert_response :unprocessable_entity
      end

      test 'should not create employee with salary exceeding maximum' do
        attrs = @valid_attributes.merge(salary: 100_000_001)
        post api_v1_employees_url, params: { employee: attrs }
        assert_response :unprocessable_entity
      end

      # Response format tests
      test 'should return timestamps in response' do
        get api_v1_employee_url(@employee)
        json_response = JSON.parse(@response.body)
        assert json_response.key?('created_at')
        assert json_response.key?('updated_at')
      end
    end
  end
end
