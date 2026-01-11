require 'test_helper'

class EmployeeTest < ActiveSupport::TestCase
  test 'should be valid with all required attributes' do
    employee = Employee.new(
      full_name: Faker::Name.name,
      job_title: Faker::Job.title,
      country: Faker::Address.country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    assert employee.valid?
  end
end
