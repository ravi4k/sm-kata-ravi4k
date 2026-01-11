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
end
