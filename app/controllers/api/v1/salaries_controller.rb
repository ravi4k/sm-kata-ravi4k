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

      private

      def set_employee
        @employee = Employee.includes(:country).find_by!(employee_id: params[:employee_id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: 'Employee not found' }, status: :not_found
      end
    end
  end
end
