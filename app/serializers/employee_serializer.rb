class EmployeeSerializer < ActiveModel::Serializer
  attributes :employee_id, :full_name, :job_title, :salary, :email, :created_at, :updated_at

  has_one :country, serializer: CountrySerializer

  def salary
    object.salary.to_s
  end
end
