# Countries with TDS rates
# As per exercise requirements:
# - India: 10% TDS
# - United States: 12% TDS
# - All other countries: 0% TDS

countries = [
  # Countries with specific TDS rates
  { code: 'IN', name: 'India', tds_rate: 10.0 },
  { code: 'US', name: 'United States', tds_rate: 12.0 },

  # Countries with no TDS (0%)
  { code: 'UK', name: 'United Kingdom', tds_rate: 0.0 },
  { code: 'CA', name: 'Canada', tds_rate: 0.0 },
  { code: 'AU', name: 'Australia', tds_rate: 0.0 },
  { code: 'DE', name: 'Germany', tds_rate: 0.0 },
  { code: 'FR', name: 'France', tds_rate: 0.0 },
  { code: 'JP', name: 'Japan', tds_rate: 0.0 },
  { code: 'SG', name: 'Singapore', tds_rate: 0.0 },
  { code: 'AE', name: 'United Arab Emirates', tds_rate: 0.0 },
  { code: 'NL', name: 'Netherlands', tds_rate: 0.0 },
  { code: 'CH', name: 'Switzerland', tds_rate: 0.0 },
  { code: 'BR', name: 'Brazil', tds_rate: 0.0 },
  { code: 'MX', name: 'Mexico', tds_rate: 0.0 },
  { code: 'ES', name: 'Spain', tds_rate: 0.0 },
  { code: 'IT', name: 'Italy', tds_rate: 0.0 },
  { code: 'SE', name: 'Sweden', tds_rate: 0.0 },
  { code: 'NO', name: 'Norway', tds_rate: 0.0 },
  { code: 'DK', name: 'Denmark', tds_rate: 0.0 },
  { code: 'FI', name: 'Finland', tds_rate: 0.0 }
]

puts 'Seeding countries...'

countries.each do |country_data|
  countries = Country.find_or_initialize_by(code: country_data[:code])
  countries.name = country_data[:name]
  countries.tds_rate = country_data[:tds_rate]
  countries.save!
end

puts "Done! #{Country.count} countries in database."
