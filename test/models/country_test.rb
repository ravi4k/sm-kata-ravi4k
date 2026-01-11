require 'test_helper'

class CountryTest < ActiveSupport::TestCase
  test 'should be valid with all required attributes' do
    country = Country.new(
      code: 'IN',
      name: 'India',
      tds_rate: 10.0
    )
    assert country.valid?
  end

  test 'should require code' do
    country = Country.new(
      name: 'India',
      tds_rate: 10.0
    )
    assert_not country.valid?
    assert_includes country.errors[:code], "can't be blank"
  end

  test 'should require name' do
    country = Country.new(
      code: 'IN',
      tds_rate: 10.0
    )
    assert_not country.valid?
    assert_includes country.errors[:name], "can't be blank"
  end

  test 'should require tds_rate' do
    country = Country.new(
      code: 'IN',
      name: 'India',
      tds_rate: nil
    )
    assert_not country.valid?
    assert_includes country.errors[:tds_rate], "can't be blank"
  end

  test 'should require unique code' do
    Country.create!(code: 'IN', name: 'India', tds_rate: 10.0)
    country = Country.new(code: 'IN', name: 'India Duplicate', tds_rate: 10.0)
    assert_not country.valid?
    assert_includes country.errors[:code], 'has already been taken'
  end

  test 'should require unique name' do
    Country.create!(code: 'IN', name: 'India', tds_rate: 10.0)
    country = Country.new(code: 'IND', name: 'India', tds_rate: 10.0)
    assert_not country.valid?
    assert_includes country.errors[:name], 'has already been taken'
  end

  test 'should require code to be 2-3 characters' do
    country = Country.new(code: 'I', name: 'India', tds_rate: 10.0)
    assert_not country.valid?
    assert country.errors[:code].any? { |msg| msg.include?('too short') }

    country = Country.new(code: 'INDI', name: 'India', tds_rate: 10.0)
    assert_not country.valid?
    assert country.errors[:code].any? { |msg| msg.include?('too long') }
  end

  test 'should require tds_rate to be non-negative' do
    country = Country.new(code: 'IN', name: 'India', tds_rate: -5.0)
    assert_not country.valid?
    assert country.errors[:tds_rate].any? { |msg| msg.include?('between') || msg.include?('greater than or equal to') }
  end

  test 'should require tds_rate to be at most 100' do
    country = Country.new(code: 'IN', name: 'India', tds_rate: 101.0)
    assert_not country.valid?
    assert country.errors[:tds_rate].any? { |msg| msg.include?('between') || msg.include?('less than or equal to') }
  end

  test 'should normalize code to uppercase' do
    country = Country.new(code: 'in', name: 'India', tds_rate: 10.0)
    country.valid?
    assert_equal 'IN', country.code
  end

  test 'should normalize name by stripping whitespace' do
    country = Country.new(code: 'IN', name: '  India  ', tds_rate: 10.0)
    country.valid?
    assert_equal 'India', country.name
  end

  test 'should have many employees' do
    country = Country.create!(code: 'IN', name: 'India', tds_rate: 10.0)
    assert_respond_to country, :employees
  end

  test 'should calculate deduction amount from gross salary' do
    country = Country.create!(code: 'IN', name: 'India', tds_rate: 10.0)
    assert_equal 10_000.0, country.calculate_deduction(100_000)
  end

  test 'should return zero deduction when tds_rate is zero' do
    country = Country.create!(code: 'UK', name: 'United Kingdom', tds_rate: 0.0)
    assert_equal 0.0, country.calculate_deduction(100_000)
  end
end
