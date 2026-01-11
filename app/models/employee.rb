class Employee < ApplicationRecord
  # Validations
  validates :full_name,
            presence: true,
            length: { minimum: EmployeeConstants::MIN_NAME_LENGTH, maximum: EmployeeConstants::MAX_NAME_LENGTH },
            format: { with: EmployeeConstants::NAME_REGEX, message: 'can only contain letters, spaces, hyphens, apostrophes, and periods' }

  validates :job_title,
            presence: true,
            length: { minimum: EmployeeConstants::MIN_JOB_TITLE_LENGTH, maximum: EmployeeConstants::MAX_JOB_TITLE_LENGTH }

  validates :country,
            presence: true,
            length: { minimum: EmployeeConstants::MIN_COUNTRY_LENGTH, maximum: EmployeeConstants::MAX_COUNTRY_LENGTH }

  validates :salary,
            presence: true,
            numericality: {
              greater_than: EmployeeConstants::MIN_SALARY,
              less_than_or_equal_to: EmployeeConstants::MAX_SALARY,
              message: "must be greater than #{EmployeeConstants::MIN_SALARY} and less than or equal to #{EmployeeConstants::MAX_SALARY.to_fs(:delimited)}"
            }
end
