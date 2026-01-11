class SalaryMetricsSerializer < ActiveModel::Serializer
  attributes :filter_by, :filter_value, :metrics

  def filter_by
    instance_options[:filter_by]
  end

  def filter_value
    instance_options[:filter_value]
  end

  def metrics
    {
      avg_salary: object.try(:avg_salary),
      min_salary: object.try(:min_salary),
      max_salary: object.try(:max_salary),
      employee_count: object.try(:employee_count)
    }.compact
  end
end
