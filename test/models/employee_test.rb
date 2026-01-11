require 'test_helper'

class EmployeeTest < ActiveSupport::TestCase
  setup do
    @country = Country.create!(code: 'IN', name: 'India', tds_rate: 10.0)
  end

  test 'should be valid with all required attributes' do
    employee = Employee.new(
      full_name: Faker::Name.name,
      job_title: Faker::Job.title,
      country: @country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    assert employee.valid?
  end

  test 'should require full_name' do
    employee = Employee.new(
      job_title: Faker::Job.title,
      country: @country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    assert_not employee.valid?
    assert_includes employee.errors[:full_name], "can't be blank"
  end

  test 'should require job_title' do
    employee = Employee.new(
      full_name: Faker::Name.name,
      country: @country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    assert_not employee.valid?
    assert_includes employee.errors[:job_title], "can't be blank"
  end

  test 'should require country' do
    employee = Employee.new(
      full_name: Faker::Name.name,
      job_title: Faker::Job.title,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    assert_not employee.valid?
    assert_includes employee.errors[:country], 'must exist'
  end

  test 'should require salary' do
    employee = Employee.new(
      full_name: Faker::Name.name,
      job_title: Faker::Job.title,
      country: @country
    )
    assert_not employee.valid?
    assert_includes employee.errors[:salary], "can't be blank"
  end

  test 'should require salary to be a positive number' do
    employee = Employee.new(
      full_name: Faker::Name.name,
      job_title: Faker::Job.title,
      country: @country,
      salary: -10_000
    )
    assert_not employee.valid?
    assert employee.errors[:salary].any? { |msg| msg.include?('must be greater than') }
  end

  test 'should require full_name to be at least 2 characters' do
    employee = Employee.new(
      full_name: 'A',
      job_title: Faker::Job.title,
      country: @country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    assert_not employee.valid?
    assert employee.errors[:full_name].any? { |msg| msg.include?('too short') }
  end

  test 'should require full_name to be at most 100 characters' do
    employee = Employee.new(
      full_name: 'A' * 101,
      job_title: Faker::Job.title,
      country: @country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    assert_not employee.valid?
    assert employee.errors[:full_name].any? { |msg| msg.include?('too long') }
  end

  test 'should reject full_name with invalid characters' do
    employee = Employee.new(
      full_name: 'John123 Doe!',
      job_title: Faker::Job.title,
      country: @country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    assert_not employee.valid?
    assert employee.errors[:full_name].any? { |msg| msg.include?('can only contain') }
  end

  test 'should accept full_name with apostrophes and hyphens' do
    employee = Employee.new(
      full_name: "Mary-Jane O'Brien",
      job_title: Faker::Job.title,
      country: @country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    assert employee.valid?
  end

  test 'should require job_title to be at least 2 characters' do
    employee = Employee.new(
      full_name: Faker::Name.name,
      job_title: 'A',
      country: @country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    assert_not employee.valid?
    assert employee.errors[:job_title].any? { |msg| msg.include?('too short') }
  end

  # Salary range tests
  test 'should reject salary exceeding maximum' do
    employee = Employee.new(
      full_name: Faker::Name.name,
      job_title: Faker::Job.title,
      country: @country,
      salary: 100_000_001
    )
    assert_not employee.valid?
    assert employee.errors[:salary].present?
  end

  test 'should auto generate employee_id' do
    employee = Employee.new(
      full_name: Faker::Name.name,
      job_title: Faker::Job.title,
      country: @country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    assert_nil employee.employee_id
    employee.save!
    assert_not_nil employee.employee_id
  end

  test 'should require unique employee_id' do
    employee_id = SecureRandom.uuid
    _existing_employee = Employee.create!(
      employee_id: employee_id,
      full_name: Faker::Name.name,
      job_title: Faker::Job.title,
      country: @country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    employee = Employee.new(
      employee_id: employee_id,
      full_name: Faker::Name.name,
      job_title: Faker::Job.title,
      country: @country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    assert_not employee.valid?
    assert_includes employee.errors[:employee_id], 'has already been taken'
  end

  test 'should save to database' do
    employee = Employee.new(
      full_name: Faker::Name.name,
      job_title: Faker::Job.title,
      country: @country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    assert employee.save
    assert_not_nil employee.id
    assert Employee.find(employee.id)
  end

  # Email validation tests
  test 'should allow blank email' do
    employee = Employee.new(
      full_name: Faker::Name.name,
      job_title: Faker::Job.title,
      country: @country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    assert employee.valid?
  end

  test 'should accept valid email format' do
    employee = Employee.new(
      full_name: Faker::Name.name,
      job_title: Faker::Job.title,
      country: @country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f,
      email: 'test@example.com'
    )
    assert employee.valid?
  end

  test 'should reject invalid email format' do
    employee = Employee.new(
      full_name: Faker::Name.name,
      job_title: Faker::Job.title,
      country: @country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f,
      email: 'invalid-email'
    )
    assert_not employee.valid?
    assert employee.errors[:email].any? { |msg| msg.include?('valid email') }
  end

  test 'should require unique email' do
    _existing_employee = Employee.create!(
      full_name: Faker::Name.name,
      job_title: Faker::Job.title,
      country: @country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f,
      email: 'unique@example.com'
    )
    employee = Employee.new(
      full_name: Faker::Name.name,
      job_title: Faker::Job.title,
      country: @country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f,
      email: 'UNIQUE@example.com' # case-insensitive
    )
    assert_not employee.valid?
    assert_includes employee.errors[:email], 'has already been taken'
  end

  # Normalization tests
  test 'should strip whitespace from full_name' do
    employee = Employee.new(
      full_name: '  John   Doe  ',
      job_title: Faker::Job.title,
      country: @country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    employee.valid?
    assert_equal 'John Doe', employee.full_name
  end

  test 'should normalize email to lowercase' do
    employee = Employee.new(
      full_name: Faker::Name.name,
      job_title: Faker::Job.title,
      country: @country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f,
      email: 'TEST@EXAMPLE.COM'
    )
    employee.valid?
    assert_equal 'test@example.com', employee.email
  end

  # Country association tests
  test 'should belong to a country' do
    employee = Employee.create!(
      full_name: 'Test Employee',
      job_title: 'Developer',
      country: @country,
      salary: 50_000.0
    )
    assert_equal @country, employee.country
    assert_equal 'India', employee.country.name
  end

  test 'should not delete country with associated employees' do
    Employee.create!(
      full_name: 'Test Employee',
      job_title: 'Developer',
      country: @country,
      salary: 50_000.0
    )
    # dependent: :restrict_with_error adds an error and returns false instead of raising exception
    assert_not @country.destroy
    assert @country.errors[:base].any? { |msg| msg.include?('Cannot delete record') }
  end
end
