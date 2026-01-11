module Api
  module V1
    class SalariesController < ApplicationController
      before_action :set_employee, only: [:show]

      resource_description do
        short 'Salary Calculations'
        description 'API for calculating employee salary with deductions'
        formats ['json']
        api_version 'v1'
      end

      api :GET, '/v1/employees/:employee_id/salary', 'Calculate salary for an employee'
      description <<-DESC
        Calculates deductions and net salary from gross salary for a given employee.

        Deduction Rules:
        - TDS (Tax Deducted at Source) is applied based on the employee's country TDS rate.
        - Net Salary = Gross Salary - TDS Deduction
      DESC
      param :employee_id, String, desc: 'Employee ID (UUID)', required: true
      returns code: 200, desc: 'Salary calculation result' do
        property :employee_id, String, desc: 'Unique employee identifier'
        property :country, String, desc: 'Country of the employee'
        property :gross_salary, :decimal, desc: 'Gross salary before deductions'
        property :tds_rate, :decimal, desc: 'TDS rate applied (percentage)'
        property :tds_deduction, :decimal, desc: 'Total TDS deduction amount'
        property :net_salary, :decimal, desc: 'Net salary after deductions'
      end
      error code: 404, desc: 'Employee not found'
      def show
        calculator = SalaryCalculator.new
        salary_data = calculator.calculate_employee_salary(@employee)

        render json: salary_data
      end

      api :GET, '/v1/salaries/metrics', 'Get overall salary metrics'
      description <<-DESC
        Returns overall salary metrics including average, minimum, and maximum salaries across all employees.
        Metrics can be filtered by country or job title using query parameters.
        Metrics to be calculated can be specified using the `metrics` query parameter (comma-separated values: avg, min, max).
      DESC
      param :filter_by, SalaryConstants::Metrics::FILTER_BY, desc: 'Filter metrics by country or job title', required: true
      param :filter_value, String, desc: 'Value for the filter (country name or job title)', required: true
      param :metrics, Array, in: SalaryConstants::Metrics::METRIC_TYPES, desc: 'Metrics to calculate (comma-separated)', required: false
      returns code: 200, desc: 'Overall salary metrics' do
        property :filter_by, String, desc: 'Filter type used (country or job_title)'
        property :filter_value, String, desc: 'Value used for filtering'
        property :metrics, Hash, desc: 'Calculated metrics' do
          property :avg_salary, :decimal, desc: 'Average salary (if requested)'
          property :min_salary, :decimal, desc: 'Minimum salary (if requested)'
          property :max_salary, :decimal, desc: 'Maximum salary (if requested)'
          property :employee_count, :number, desc: 'Total number of employees (if requested)'
        end
      end
      error code: 400, desc: 'Invalid parameters'
      def metrics
        filter_by = params[:filter_by]
        filter_value = params[:filter_value]
        metrics = params[:metrics] || SalaryConstants::Metrics::METRIC_TYPES

        calculator = SalaryCalculator.new
        aggregate_record = calculator.calculate_metrics(
          filter_by: filter_by,
          filter_value: filter_value,
          metrics: metrics
        )
      rescue ArgumentError => e
        render json: { error: e.message }, status: :bad_request
      else
        render json: aggregate_record,
               serializer: SalaryMetricsSerializer,
               filter_by: filter_by,
               filter_value: filter_value
      end

      private

      def set_employee
        @employee = Employee.includes(:country).find_by!(employee_id: params[:employee_id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: 'Employee not found' }, status: :not_found
      end
    end
  end
end
