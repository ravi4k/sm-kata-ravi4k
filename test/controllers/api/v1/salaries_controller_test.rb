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

  test 'should return metrics filtered by job_title with all metrics' do
    Employee.create!(full_name: 'John Doe', job_title: 'Software Engineer', country: @india, salary: 100_000.0)
    Employee.create!(full_name: 'Jane Smith', job_title: 'Software Engineer', country: @usa, salary: 150_000.0)
    Employee.create!(full_name: 'Bob Wilson', job_title: 'Designer', country: @uk, salary: 80_000.0)

    get metrics_api_v1_salaries_url, params: {
      filter_by: 'job_title',
      filter_value: 'Software Engineer',
      metrics: %w[avg min max count]
    }

    assert_response :success
    json_response = JSON.parse(response.body)

    assert_equal 'job_title', json_response['filter_by']
    assert_equal 'Software Engineer', json_response['filter_value']
    assert_equal 125_000.0, json_response['metrics']['avg_salary']
    assert_equal 100_000.0, json_response['metrics']['min_salary']
    assert_equal 150_000.0, json_response['metrics']['max_salary']
    assert_equal 2, json_response['metrics']['employee_count']
  end

  test 'should return only requested metrics' do
    Employee.create!(full_name: 'John Doe', job_title: 'Software Engineer', country: @india, salary: 100_000.0)
    Employee.create!(full_name: 'Jane Smith', job_title: 'Product Manager', country: @india, salary: 150_000.0)

    get metrics_api_v1_salaries_url, params: {
      filter_by: 'country',
      filter_value: 'IN',
      metrics: %w[avg min]
    }

    assert_response :success
    json_response = JSON.parse(response.body)

    assert_equal 125_000.0, json_response['metrics']['avg_salary']
    assert_equal 100_000.0, json_response['metrics']['min_salary']
    assert_nil json_response['metrics']['max_salary']
    assert_nil json_response['metrics']['employee_count']
  end

  test 'should return single metric when only one requested' do
    Employee.create!(full_name: 'John Doe', job_title: 'Software Engineer', country: @india, salary: 100_000.0)

    get metrics_api_v1_salaries_url, params: {
      filter_by: 'country',
      filter_value: 'IN',
      metrics: %w[count]
    }

    assert_response :success
    json_response = JSON.parse(response.body)

    assert_equal 1, json_response['metrics']['employee_count']
    assert_nil json_response['metrics']['avg_salary']
    assert_nil json_response['metrics']['min_salary']
    assert_nil json_response['metrics']['max_salary']
  end

  test 'should return 400 for invalid filter_by parameter' do
    get metrics_api_v1_salaries_url, params: {
      filter_by: 'invalid_filter',
      filter_value: 'some_value',
      metrics: %w[avg]
    }

    assert_response :bad_request
    json_response = JSON.parse(response.body)
    assert_match(/Invalid filter_by parameter/, json_response['error'])
  end

  test 'should return 400 for missing filter_value parameter' do
    get metrics_api_v1_salaries_url, params: {
      filter_by: 'country',
      filter_value: '',
      metrics: %w[avg]
    }

    assert_response :bad_request
    json_response = JSON.parse(response.body)
    assert_match(/filter_value parameter cannot be blank/, json_response['error'])
  end

  test 'should return 400 for invalid country code' do
    get metrics_api_v1_salaries_url, params: {
      filter_by: 'country',
      filter_value: 'INVALID',
      metrics: %w[avg]
    }

    assert_response :bad_request
    json_response = JSON.parse(response.body)
    assert_match(/Invalid country code/, json_response['error'])
  end

  test 'should return 400 for invalid metrics parameter' do
    get metrics_api_v1_salaries_url, params: {
      filter_by: 'country',
      filter_value: 'IN',
      metrics: %w[invalid_metric]
    }

    assert_response :bad_request
    json_response = JSON.parse(response.body)
    assert_match(/Invalid metrics parameter/, json_response['error'])
  end

  test 'should return 400 when metrics array is empty' do
    get metrics_api_v1_salaries_url, params: {
      filter_by: 'country',
      filter_value: 'IN',
      metrics: []
    }

    assert_response :bad_request
    json_response = JSON.parse(response.body)
    # Empty array fails validation with "at least one metric must be specified"
    assert json_response['error'].present?
  end

  test 'should return metrics for single employee' do
    Employee.create!(full_name: 'John Doe', job_title: 'Software Engineer', country: @india, salary: 100_000.0)

    get metrics_api_v1_salaries_url, params: {
      filter_by: 'country',
      filter_value: 'IN',
      metrics: %w[avg min max count]
    }

    assert_response :success
    json_response = JSON.parse(response.body)

    assert_equal 100_000.0, json_response['metrics']['avg_salary']
    assert_equal 100_000.0, json_response['metrics']['min_salary']
    assert_equal 100_000.0, json_response['metrics']['max_salary']
    assert_equal 1, json_response['metrics']['employee_count']
  end

  test 'should return empty metrics when no employees match filter' do
    Employee.create!(full_name: 'John Doe', job_title: 'Software Engineer', country: @india, salary: 100_000.0)

    get metrics_api_v1_salaries_url, params: {
      filter_by: 'country',
      filter_value: 'US',
      metrics: %w[avg min max count]
    }

    assert_response :success
    json_response = JSON.parse(response.body)

    assert_nil json_response['metrics']['avg_salary']
    assert_nil json_response['metrics']['min_salary']
    assert_nil json_response['metrics']['max_salary']
    assert_equal 0, json_response['metrics']['employee_count']
  end

  test 'should calculate metrics with decimal salaries correctly' do
    Employee.create!(full_name: 'John Doe', job_title: 'Software Engineer', country: @india, salary: 100_000.50)
    Employee.create!(full_name: 'Jane Smith', job_title: 'Product Manager', country: @india, salary: 150_000.75)

    get metrics_api_v1_salaries_url, params: {
      filter_by: 'country',
      filter_value: 'IN',
      metrics: %w[avg min max]
    }

    assert_response :success
    json_response = JSON.parse(response.body)

    assert_equal 125_000.625, json_response['metrics']['avg_salary']
    assert_equal 100_000.50, json_response['metrics']['min_salary']
    assert_equal 150_000.75, json_response['metrics']['max_salary']
  end
end
