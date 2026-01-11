module Api
  module V1
    class EmployeesController < ApplicationController
      before_action :verify_and_set_country, only: [:create, :update]
      before_action :set_employee, only: [:show, :update, :destroy]

      # Pagination defaults
      DEFAULT_PAGE = 1
      DEFAULT_PER_PAGE = 25
      MAX_PER_PAGE = 100

      resource_description do
        short 'Employees'
        description 'API for managing employees'
        formats ['json']
        api_version 'v1'
      end

      def_param_group :employee do
        param :employee, Hash, desc: 'Employee attributes', required: true do
          param :full_name, String, desc: 'Full name of the employee (2-100 characters, letters only)', required: true
          param :job_title, String, desc: 'Job title of the employee (2-100 characters)', required: true
          param :country_code, String, desc: 'Country code (e.g., "IN", "US", "UK")', required: true
          param :salary, :decimal, desc: 'Salary of the employee (must be positive, max 100 million)', required: true
          param :email, String, desc: 'Email address of the employee (optional, must be unique)', required: false
        end
      end

      api :GET, '/v1/employees', 'List all employees'
      description 'Returns a paginated list of employees with optional filtering'
      param :page, :number, desc: 'Page number (default: 1)', required: false
      param :per_page, :number, desc: "Items per page (default: #{DEFAULT_PER_PAGE}, max: #{MAX_PER_PAGE})", required: false
      param :filters, Hash, desc: 'Filtering options', required: false do
        param :country, String, desc: 'Filter by country', required: false
        param :job_title, String, desc: 'Filter by job title', required: false
        param :name, String, desc: 'Search by name (partial match)', required: false
        param :min_salary, :decimal, desc: 'Minimum salary filter', required: false
        param :max_salary, :decimal, desc: 'Maximum salary filter', required: false
      end
      param :sort, ['name', 'salary', 'created_at'], desc: 'Sort by field (name, salary, created_at)', required: false
      param :order, ['asc', 'desc'], desc: 'Sort order (asc or desc)', required: false
      returns code: 200, desc: 'List of employees with pagination metadata' do
        property :employees, Array, desc: 'Array of employee objects'
        property :meta, Hash, desc: 'Pagination metadata'
      end
      def index
        @employees = filter_employees(Employee.includes(:country))
        @employees = sort_employees(@employees)
        @employees = paginate(@employees)

        render json: {
          employees: ActiveModelSerializers::SerializableResource.new(@employees, each_serializer: EmployeeSerializer),
          meta: pagination_meta(@employees)
        }
      end

      api :GET, '/v1/employees/:id', 'Show an employee'
      description 'Returns details of a specific employee'
      param :id, String, desc: 'Employee ID (UUID)', required: true
      returns code: 200, desc: 'Employee details' do
        property :employee_id, String, desc: 'Unique employee identifier'
        property :full_name, String, desc: 'Full name of the employee'
        property :job_title, String, desc: 'Job title of the employee'
        property :country, String, desc: 'Country of the employee'
        property :salary, :decimal, desc: 'Salary of the employee'
        property :email, String, desc: 'Email address of the employee'
      end
      error code: 404, desc: 'Employee not found'
      def show
        render json: @employee, serializer: EmployeeSerializer
      end

      api :POST, '/v1/employees', 'Create a new employee'
      description 'Creates a new employee with the provided attributes'
      param_group :employee
      returns code: 201, desc: 'Employee created successfully' do
        property :employee_id, String, desc: 'Unique employee identifier'
        property :full_name, String, desc: 'Full name of the employee'
        property :job_title, String, desc: 'Job title of the employee'
        property :country, String, desc: 'Country of the employee'
        property :salary, :decimal, desc: 'Salary of the employee'
        property :email, String, desc: 'Email address of the employee'
      end
      error code: 422, desc: 'Validation errors'
      error code: 400, desc: 'Bad request - missing parameters'
      def create
        @employee = Employee.new(employee_params)

        if @employee.save
          render json: @employee, serializer: EmployeeSerializer, status: :created
        else
          render json: { errors: @employee.errors }, status: :unprocessable_entity
        end
      end

      api :PATCH, '/v1/employees/:id', 'Update an employee'
      api :PUT, '/v1/employees/:id', 'Update an employee'
      description 'Updates an existing employee with the provided attributes'
      param :employee_id, String, desc: 'Employee ID (UUID)', required: true
      param_group :employee
      returns code: 200, desc: 'Employee updated successfully' do
        property :employee_id, String, desc: 'Unique employee identifier'
        property :full_name, String, desc: 'Full name of the employee'
        property :job_title, String, desc: 'Job title of the employee'
        property :country, String, desc: 'Country of the employee'
        property :salary, :decimal, desc: 'Salary of the employee'
        property :email, String, desc: 'Email address of the employee'
      end
      error code: 404, desc: 'Employee not found'
      error code: 422, desc: 'Validation errors'
      def update
        if @employee.update(employee_params)
          render json: @employee, serializer: EmployeeSerializer
        else
          render json: { errors: @employee.errors }, status: :unprocessable_entity
        end
      end

      api :DELETE, '/v1/employees/:id', 'Delete an employee'
      description 'Deletes an employee from the system'
      param :employee_id, String, desc: 'Employee ID (UUID)', required: true
      returns code: 204, desc: 'Employee deleted successfully (no content)'
      error code: 404, desc: 'Employee not found'
      def destroy
        @employee.destroy
        head :no_content
      end

      private

      def set_employee
        @employee = Employee.includes(:country).find_by!(employee_id: params[:employee_id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: 'Employee not found' }, status: :not_found
      end

      def employee_params
        params.require(:employee).permit(:employee_id, :full_name, :job_title, :country_id, :salary, :email)
      end

      def filter_employees(employees)
        if params.dig(:filters, :country).present?
          employees = employees.joins(:country).where(countries: { name: params[:filters][:country] })
        end
        employees = employees.where(job_title: params[:filters][:job_title]) if params.dig(:filters, :job_title).present?
        employees = employees.where('full_name LIKE ?', "%#{params[:filters][:name]}%") if params.dig(:filters, :name).present?
        employees = employees.where('salary >= ?', params[:filters][:min_salary]) if params.dig(:filters, :min_salary).present?
        employees = employees.where('salary <= ?', params[:filters][:max_salary]) if params.dig(:filters, :max_salary).present?
        employees
      end

      def sort_employees(employees)
        sort_field = params[:sort]&.downcase
        sort_order = params[:order]&.downcase == 'asc' ? :asc : :desc

        case sort_field
        when 'name'
          employees.order(full_name: sort_order)
        when 'salary'
          employees.order(salary: sort_order)
        when 'created_at'
          employees.order(created_at: sort_order)
        else
          employees.order(created_at: :desc)
        end
      end

      def paginate(employees)
        page = [params[:page].to_i, DEFAULT_PAGE].max
        per_page = [(params[:per_page] || DEFAULT_PER_PAGE).to_i, MAX_PER_PAGE].min

        employees.limit(per_page).offset((page - 1) * per_page)
      end

      def pagination_meta(employees)
        page = [params[:page].to_i, DEFAULT_PAGE].max
        per_page = [(params[:per_page] || DEFAULT_PER_PAGE).to_i, MAX_PER_PAGE].min
        total_count = count_total_employees

        {
          current_page: page,
          per_page: per_page,
          total_count: total_count,
          total_pages: (total_count.to_f / per_page).ceil
        }
      end

      def count_total_employees
        filter_employees(Employee.all).count
      end

      def verify_and_set_country
        country_code = params.dig(:employee, :country_code)
        return if country_code.blank?

        country = Country.find_by(code: country_code)
        if country.blank?
          render json: { error: 'Invalid country code' }, status: :bad_request
        else
          params[:employee][:country_id] = country.id
          params[:employee].delete(:country_code)
        end
      end
    end
  end
end
