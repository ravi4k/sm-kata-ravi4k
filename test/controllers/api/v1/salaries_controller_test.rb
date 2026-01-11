require 'test_helper'

class Api::V1::SalariesControllerTest < ActionDispatch::IntegrationTest
  setup do
    @india = Country.create!(code: 'IN', name: 'India', tds_rate: 10.0)
    @usa = Country.create!(code: 'US', name: 'United States', tds_rate: 12.0)
    @uk = Country.create!(code: 'UK', name: 'United Kingdom', tds_rate: 0.0)
  end

  test 'should calculate salary for Indian employee' do
    employee = Employee.create!(
      full_name: 'John Doe',
      job_title: 'Software Engineer',
      country: @india,
      salary: 100_000.0
    )

    get salary_api_v1_employee_url(employee)

    assert_response :success
    json_response = JSON.parse(response.body)

    assert_equal employee.employee_id, json_response['employee_id']
    assert_equal @india.name, json_response['country']
    assert_equal 100_000.0, json_response['gross_salary']
    assert_equal 10_000.0, json_response['tds_deduction']
    assert_equal 90_000.0, json_response['net_salary']
    assert_equal 10.0, json_response['tds_rate']
  end

  test 'should calculate salary for US employee' do
    employee = Employee.create!(
      full_name: 'Jane Smith',
      job_title: 'Product Manager',
      country: @usa,
      salary: 150_000.0
    )

    get salary_api_v1_employee_url(employee)

    assert_response :success
    json_response = JSON.parse(response.body)

    assert_equal 150000.0, json_response['gross_salary']
    assert_equal 18_000.0, json_response['tds_deduction']
    assert_equal 132_000.0, json_response['net_salary']
    assert_equal 12.0, json_response['tds_rate']
    assert_equal @usa.name, json_response['country']
  end

  test 'should calculate salary for UK employee with no deductions' do
    employee = Employee.create!(
      full_name: 'Bob Wilson',
      job_title: 'Designer',
      country: @uk,
      salary: 80_000.0
    )

    get salary_api_v1_employee_url(employee)

    assert_response :success
    json_response = JSON.parse(response.body)

    assert_equal 80_000.0, json_response['gross_salary']
    assert_equal 0.0, json_response['tds_deduction']
    assert_equal 80_000.0, json_response['net_salary']
    assert_equal 0.0, json_response['tds_rate']
    assert_equal @uk.name, json_response['country']
  end

  test 'should return 404 for non-existent employee' do
    get salary_api_v1_employee_url(employee_id: 'non-existent-id')

    assert_response :not_found
    json_response = JSON.parse(response.body)
    assert_equal 'Employee not found', json_response['error']
  end

  # Metrics endpoint tests
  test 'should return metrics filtered by country with all metrics' do
    Employee.create!(full_name: 'John Doe', job_title: 'Software Engineer', country: @india, salary: 100_000.0)
    Employee.create!(full_name: 'Jane Smith', job_title: 'Product Manager', country: @india, salary: 150_000.0)
    Employee.create!(full_name: 'Bob Wilson', job_title: 'Designer', country: @usa, salary: 80_000.0)

    get metrics_api_v1_salaries_url, params: {
      filter_by: 'country',
      filter_value: 'IN',
      metrics: %w[avg min max count]
    }

    assert_response :success
    json_response = JSON.parse(response.body)

    assert_equal 'country', json_response['filter_by']
    assert_equal 'IN', json_response['filter_value']
    assert_equal 125_000.0, json_response['metrics']['avg_salary']
    assert_equal 100_000.0, json_response['metrics']['min_salary']
    assert_equal 150_000.0, json_response['metrics']['max_salary']
    assert_equal 2, json_response['metrics']['employee_count']
  end
end
