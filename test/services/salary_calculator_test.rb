require 'test_helper'

class SalaryCalculatorTest < ActiveSupport::TestCase
  setup do
    @calculator = SalaryCalculator.new
    @india = Country.create!(code: 'IN', name: 'India', tds_rate: 10.0)
    @usa = Country.create!(code: 'US', name: 'United States', tds_rate: 12.0)
    @uk = Country.create!(code: 'UK', name: 'United Kingdom', tds_rate: 0.0)
  end

  # ============================================================
  # Tests for calculate_employee_salary
  # ============================================================

  test 'should calculate salary for Indian employee with 10% TDS' do
    employee = Employee.create!(
      full_name: 'John Doe',
      job_title: 'Software Engineer',
      country: @india,
      salary: 100_000.0
    )

    result = @calculator.calculate_employee_salary(employee)

    assert_equal 100_000.0, result[:gross_salary]
    assert_equal 10_000.0, result[:tds_deduction]
    assert_equal 90_000.0, result[:net_salary]
    assert_equal 10.0, result[:tds_rate]
    assert_equal 'India', result[:country]
  end

  test 'should calculate salary for US employee with 12% TDS' do
    employee = Employee.create!(
      full_name: 'Jane Smith',
      job_title: 'Product Manager',
      country: @usa,
      salary: 150_000.0
    )

    result = @calculator.calculate_employee_salary(employee)

    assert_equal 150_000.0, result[:gross_salary]
    assert_equal 18_000.0, result[:tds_deduction]
    assert_equal 132_000.0, result[:net_salary]
    assert_equal 12.0, result[:tds_rate]
    assert_equal 'United States', result[:country]
  end

  test 'should calculate salary for UK employee with no TDS' do
    employee = Employee.create!(
      full_name: 'Bob Wilson',
      job_title: 'Designer',
      country: @uk,
      salary: 80_000.0
    )

    result = @calculator.calculate_employee_salary(employee)

    assert_equal 80_000.0, result[:gross_salary]
    assert_equal 0.0, result[:tds_deduction]
    assert_equal 80_000.0, result[:net_salary]
    assert_equal 0.0, result[:tds_rate]
    assert_equal 'United Kingdom', result[:country]
  end

  test 'should handle decimal salaries correctly' do
    employee = Employee.create!(
      full_name: 'Alice Brown',
      job_title: 'Analyst',
      country: @india,
      salary: 75_555.55
    )

    result = @calculator.calculate_employee_salary(employee)

    assert_in_delta 75_555.55, result[:gross_salary], 0.01
    assert_in_delta 7_555.56, result[:tds_deduction], 0.01
    assert_in_delta 67_999.99, result[:net_salary], 0.01
  end

  test 'should include employee details in result' do
    employee = Employee.create!(
      full_name: 'Test Employee',
      job_title: 'Test Title',
      country: @india,
      salary: 50_000.0
    )

    result = @calculator.calculate_employee_salary(employee)

    assert_equal employee.employee_id, result[:employee_id]
    assert_equal @india.name, result[:country]
    assert_equal 50_000.0, result[:gross_salary]
    assert_equal 5_000.0, result[:tds_deduction]
    assert_equal 45_000.0, result[:net_salary]
    assert_equal 10.0, result[:tds_rate]
  end

  # ============================================================
  # Tests for calculate_metrics
  # ============================================================

  class CalculateMetricsTest < ActiveSupport::TestCase
    setup do
      @calculator = SalaryCalculator.new
      @india = Country.create!(code: 'IN', name: 'India', tds_rate: 10.0)
      @usa = Country.create!(code: 'US', name: 'United States', tds_rate: 12.0)

      # Create employees for India
      Employee.create!(full_name: 'John Doe', job_title: 'Software Engineer', country: @india, salary: 100_000.0)
      Employee.create!(full_name: 'Jane Smith', job_title: 'Software Engineer', country: @india, salary: 120_000.0)
      Employee.create!(full_name: 'Alice Brown', job_title: 'Product Manager', country: @india, salary: 80_000.0)

      # Create employees for USA
      Employee.create!(full_name: 'Bob Wilson', job_title: 'Software Engineer', country: @usa, salary: 150_000.0)
      Employee.create!(full_name: 'Charlie Davis', job_title: 'Designer', country: @usa, salary: 90_000.0)
    end

    # Validation error tests
    test 'should raise error for invalid filter_by parameter' do
      error = assert_raises(ArgumentError) do
        @calculator.calculate_metrics(filter_by: 'invalid', filter_value: 'test', metrics: ['avg'])
      end

      assert_match(/Invalid filter_by parameter/, error.message)
    end

    test 'should raise error for blank filter_value' do
      error = assert_raises(ArgumentError) do
        @calculator.calculate_metrics(filter_by: 'country', filter_value: '', metrics: ['avg'])
      end

      assert_match(/filter_value parameter cannot be blank/, error.message)
    end

    test 'should raise error for invalid country code' do
      error = assert_raises(ArgumentError) do
        @calculator.calculate_metrics(filter_by: 'country', filter_value: 'INVALID', metrics: ['avg'])
      end

      assert_match(/Invalid country code/, error.message)
    end

    test 'should raise error for empty metrics array' do
      error = assert_raises(ArgumentError) do
        @calculator.calculate_metrics(filter_by: 'country', filter_value: 'IN', metrics: [])
      end

      assert_match(/at least one metric must be specified/, error.message)
    end

    test 'should raise error for invalid metric type' do
      error = assert_raises(ArgumentError) do
        @calculator.calculate_metrics(filter_by: 'country', filter_value: 'IN', metrics: ['invalid_metric'])
      end

      assert_match(/Invalid metrics parameter/, error.message)
    end

    test 'should raise error when metrics array contains mix of valid and invalid types' do
      error = assert_raises(ArgumentError) do
        @calculator.calculate_metrics(filter_by: 'country', filter_value: 'IN', metrics: %w[avg invalid_metric])
      end

      assert_match(/Invalid metrics parameter/, error.message)
    end

    # Filter by country tests
    test 'should calculate average salary for employees filtered by country' do
      result = @calculator.calculate_metrics(filter_by: 'country', filter_value: 'IN', metrics: ['avg'])

      assert_in_delta 100_000.0, result.avg_salary, 0.01 # (100000 + 120000 + 80000) / 3
    end

    test 'should calculate min salary for employees filtered by country' do
      result = @calculator.calculate_metrics(filter_by: 'country', filter_value: 'IN', metrics: ['min'])

      assert_equal 80_000.0, result.min_salary
    end

    test 'should calculate max salary for employees filtered by country' do
      result = @calculator.calculate_metrics(filter_by: 'country', filter_value: 'IN', metrics: ['max'])

      assert_equal 120_000.0, result.max_salary
    end

    test 'should calculate employee count for employees filtered by country' do
      result = @calculator.calculate_metrics(filter_by: 'country', filter_value: 'IN', metrics: ['count'])

      assert_equal 3, result.employee_count
    end

    test 'should calculate multiple metrics at once for country filter' do
      result = @calculator.calculate_metrics(filter_by: 'country', filter_value: 'IN', metrics: %w[avg min max count])

      assert_in_delta 100_000.0, result.avg_salary, 0.01
      assert_equal 80_000.0, result.min_salary
      assert_equal 120_000.0, result.max_salary
      assert_equal 3, result.employee_count
    end

    # Filter by job_title tests
    test 'should calculate average salary for employees filtered by job_title' do
      result = @calculator.calculate_metrics(filter_by: 'job_title', filter_value: 'Software Engineer', metrics: ['avg'])

      # India: 100000 + 120000, USA: 150000 => avg = 370000 / 3
      assert_in_delta 123_333.33, result.avg_salary, 0.01
    end

    test 'should calculate min salary for employees filtered by job_title' do
      result = @calculator.calculate_metrics(filter_by: 'job_title', filter_value: 'Software Engineer', metrics: ['min'])

      assert_equal 100_000.0, result.min_salary
    end

    test 'should calculate max salary for employees filtered by job_title' do
      result = @calculator.calculate_metrics(filter_by: 'job_title', filter_value: 'Software Engineer', metrics: ['max'])

      assert_equal 150_000.0, result.max_salary
    end

    test 'should calculate employee count for employees filtered by job_title' do
      result = @calculator.calculate_metrics(filter_by: 'job_title', filter_value: 'Software Engineer', metrics: ['count'])

      assert_equal 3, result.employee_count
    end

    test 'should calculate multiple metrics at once for job_title filter' do
      result = @calculator.calculate_metrics(filter_by: 'job_title', filter_value: 'Software Engineer', metrics: %w[avg min max count])

      assert_in_delta 123_333.33, result.avg_salary, 0.01
      assert_equal 100_000.0, result.min_salary
      assert_equal 150_000.0, result.max_salary
      assert_equal 3, result.employee_count
    end

    # Edge cases
    test 'should return nil for metrics when no employees match the filter' do
      result = @calculator.calculate_metrics(filter_by: 'job_title', filter_value: 'CEO', metrics: %w[avg min max count])

      assert_nil result.avg_salary
      assert_nil result.min_salary
      assert_nil result.max_salary
      assert_equal 0, result.employee_count
    end

    test 'should handle single employee in filter result' do
      result = @calculator.calculate_metrics(filter_by: 'job_title', filter_value: 'Designer', metrics: %w[avg min max count])

      assert_in_delta 90_000.0, result.avg_salary, 0.01
      assert_equal 90_000.0, result.min_salary
      assert_equal 90_000.0, result.max_salary
      assert_equal 1, result.employee_count
    end
  end
end
