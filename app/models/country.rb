class Country < ApplicationRecord
  # Associations
  has_many :employees, dependent: :restrict_with_error

  # Callbacks
  before_validation :normalize_attributes

  # Validations
  validates :code,
            presence: true,
            uniqueness: { case_sensitive: false },
            length: { minimum: CountryConstants::MIN_CODE_LENGTH, maximum: CountryConstants::MAX_CODE_LENGTH },
            format: { with: CountryConstants::CODE_REGEX, message: 'must be 2-3 uppercase letters' }

  validates :name,
            presence: true,
            uniqueness: { case_sensitive: false },
            length: { minimum: CountryConstants::MIN_NAME_LENGTH, maximum: CountryConstants::MAX_NAME_LENGTH }

  validates :tds_rate,
            presence: true,
            numericality: {
              greater_than_or_equal_to: CountryConstants::MIN_TDS_RATE,
              less_than_or_equal_to: CountryConstants::MAX_TDS_RATE,
              message: "must be between #{CountryConstants::MIN_TDS_RATE} and #{CountryConstants::MAX_TDS_RATE}"
            }

  # Calculate deduction amount for a given gross salary
  # @param gross_salary [Numeric] The gross salary amount
  # @return [Float] The deduction amount
  def calculate_deduction(gross_salary)
    (gross_salary * tds_rate / 100.0).round(2).to_f
  end

  private

  def normalize_attributes
    self.code = code.strip.upcase if code.present?
    self.name = name.strip.gsub(/\s+/, ' ') if name.present?
  end
end
