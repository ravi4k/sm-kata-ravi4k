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

  test 'should require full_name' do
    employee = Employee.new(
      job_title: Faker::Job.title,
      country: Faker::Address.country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    assert_not employee.valid?
    assert_includes employee.errors[:full_name], "can't be blank"
  end

  test 'should require job_title' do
    employee = Employee.new(
      full_name: Faker::Name.name,
      country: Faker::Address.country,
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
    assert_includes employee.errors[:country], "can't be blank"
  end

  test 'should require salary' do
    employee = Employee.new(
      full_name: Faker::Name.name,
      job_title: Faker::Job.title,
      country: Faker::Address.country
    )
    assert_not employee.valid?
    assert_includes employee.errors[:salary], "can't be blank"
  end

  test 'should require salary to be a positive number' do
    employee = Employee.new(
      full_name: Faker::Name.name,
      job_title: Faker::Job.title,
      country: Faker::Address.country,
      salary: -10_000
    )
    assert_not employee.valid?
    assert employee.errors[:salary].any? { |msg| msg.include?('must be greater than') }
  end

  test 'should require full_name to be at least 2 characters' do
    employee = Employee.new(
      full_name: 'A',
      job_title: Faker::Job.title,
      country: Faker::Address.country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    assert_not employee.valid?
    assert employee.errors[:full_name].any? { |msg| msg.include?('too short') }
  end

  test 'should require full_name to be at most 100 characters' do
    employee = Employee.new(
      full_name: 'A' * 101,
      job_title: Faker::Job.title,
      country: Faker::Address.country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    assert_not employee.valid?
    assert employee.errors[:full_name].any? { |msg| msg.include?('too long') }
  end

  test 'should reject full_name with invalid characters' do
    employee = Employee.new(
      full_name: 'John123 Doe!',
      job_title: Faker::Job.title,
      country: Faker::Address.country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    assert_not employee.valid?
    assert employee.errors[:full_name].any? { |msg| msg.include?('can only contain') }
  end

  test 'should accept full_name with apostrophes and hyphens' do
    employee = Employee.new(
      full_name: "Mary-Jane O'Brien",
      job_title: Faker::Job.title,
      country: Faker::Address.country,
      salary: Faker::Number.between(from: 10_000, to: 100_000).to_f
    )
    assert employee.valid?
  end

  test 'should reject salary exceeding maximum' do
    employee = Employee.new(
      full_name: Faker::Name.name,
      job_title: Faker::Job.title,
      country: Faker::Address.country,
      salary: 100_000_001
    )
    assert_not employee.valid?
    assert employee.errors[:salary].present?
  end
end
