module Api
  module V1
    class EmployeesController < ApplicationController
      before_action :set_employee, only: [:show, :update, :destroy]

      # Pagination defaults
      DEFAULT_PAGE = 1
      DEFAULT_PER_PAGE = 25
      MAX_PER_PAGE = 100

      def index
        @employees = filter_employees(Employee.all)
        @employees = sort_employees(@employees)
        @employees = paginate(@employees)

        render json: {
          employees: ActiveModelSerializers::SerializableResource.new(@employees, each_serializer: EmployeeSerializer),
          meta: pagination_meta(@employees)
        }
      end

      def show
        render json: @employee, serializer: EmployeeSerializer
      end

      def create
        @employee = Employee.new(employee_params)

        if @employee.save
          render json: @employee, serializer: EmployeeSerializer, status: :created
        else
          render json: { errors: @employee.errors }, status: :unprocessable_entity
        end
      end

      def update
        if @employee.update(employee_params)
          render json: @employee, serializer: EmployeeSerializer
        else
          render json: { errors: @employee.errors }, status: :unprocessable_entity
        end
      end

      def destroy
        @employee.destroy
        head :no_content
      end

      private

      def filter_employees(employees)
        employees = employees.where(country: params[:filters][:country]) if params.dig(:filters, :country).present?
        employees = employees.where(job_title: params[:filters][:job_title]) if params.dig(:filters, :job_title).present?
        employees = employees.where('full_name ILIKE ?', "%#{params[:filters][:name]}%") if params.dig(:filters, :name).present?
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

      def set_employee
        @employee = Employee.find_by!(employee_id: params[:employee_id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: 'Employee not found' }, status: :not_found
      end

      def employee_params
        params.require(:employee).permit(:employee_id, :full_name, :job_title, :country, :salary, :email)
      end
    end
  end
end
