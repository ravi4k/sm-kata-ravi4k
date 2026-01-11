# Service class for calculating employee salary with deductions
#
# @example
#   calculator = SalaryCalculator.new
#   result = calculator.calculate_employee_salary(employee)
#   result[:net_salary] # => 90000.0
#
class SalaryCalculator
  # Calculate the salary breakdown including deductions
  # @param employee [Employee] The employee object for whom to calculate the salary
  # @return [Hash] A hash containing salary details
  def calculate_employee_salary(employee)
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

  def calculate_metrics(filter_by:, filter_value:, metrics: [])
    validate_metrics_params(filter_by, filter_value, metrics)

    employees = filter_employees(Employee.all, filter_by, filter_value)
    aggregate_employee_salaries(employees, metrics)
  end

  private

  def aggregate_employee_salaries(employees, metrics)
    if metrics.include?('avg')
      employees = employees.select('AVG(salary) AS avg_salary')
    end

    if metrics.include?('min')
      employees = employees.select('MIN(salary) AS min_salary')
    end

    if metrics.include?('max')
      employees = employees.select('MAX(salary) AS max_salary')
    end

    if metrics.include?('count')
      employees = employees.select('COUNT(*) AS employee_count')
    end

    employees.last
  end

  def filter_employees(employees, filter_by, filter_value)
    case filter_by
    when 'country'
      employees.joins(:country).where(countries: { code: filter_value })
    when 'job_title'
      employees.where(job_title: filter_value)
    else
      employees
    end
  end

  def validate_metrics_params(filter_by, filter_value, metrics)
    unless SalaryConstants::Metrics::FILTER_BY.include?(filter_by)
      raise ArgumentError, "Invalid filter_by parameter. Allowed values: #{SalaryConstants::Metrics::FILTER_BY.join(', ')}"
    end

    if filter_value.blank?
      raise ArgumentError, 'filter_value parameter cannot be blank'
    end

    if filter_by == 'country' && !Country.exists?(code: filter_value)
      raise ArgumentError, "Invalid country code: #{filter_value}"
    end

    if metrics.blank?
      raise ArgumentError, 'at least one metric must be specified'
    end

    unless metrics.all? { |metric| SalaryConstants::Metrics::METRIC_TYPES.include?(metric) }
      raise ArgumentError, "Invalid metrics parameter. Allowed values: #{SalaryConstants::Metrics::METRIC_TYPES.join(', ')}"
    end
  end
end
