Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Apipie API documentation
  apipie

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get 'up' => 'rails/health#show', as: :rails_health_check

  # Defines all the API routes
  namespace :api do
    # Defines all the version 1 routes
    namespace :v1 do
      resources :employees, param: :employee_id do
        get :salary, controller: :salaries, action: :show, on: :member
      end

      resources :salaries, only: [] do
        get :metrics, on: :collection
      end
    end
  end
end
