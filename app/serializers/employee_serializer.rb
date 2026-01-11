class EmployeeSerializer < ActiveModel::Serializer
  attributes :employee_id, :full_name, :job_title, :country, :salary, :email, :created_at, :updated_at

  def salary
    object.salary.to_s
  end
end
