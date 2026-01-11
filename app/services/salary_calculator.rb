# Service class for calculating employee salary with deductions
#
# @example
#   calculator = SalaryCalculator.new(employee)
#   result = calculator.calculate
#   result[:net_salary] # => 90000.0
#
class SalaryCalculator
  attr_reader :employee

  # @param employee [Employee] The employee for salary calculation
  def initialize(employee)
    @employee = employee
  end

  # Calculate the salary breakdown including deductions
  # @return [Hash] A hash containing salary details
  def calculate
    gross_salary = employee.gross_salary.to_f
    raise ArgumentError, 'Gross salary must be a positive number' if gross_salary <= 0

    country = employee.country
    tds_deduction = country.calculate_deduction(gross_salary)
    net_salary = (gross_salary - tds_deduction).round(2)

    {
      employee_id: employee.employee_id,
      country: country.name,
      gross_salary: gross_salary,
      tds_rate: country.tds_rate.to_f,
      tds_deduction: tds_deduction,
      net_salary: net_salary
    }
  end
end
