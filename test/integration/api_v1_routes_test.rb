require 'test_helper'

class ApiV1RoutesTest < ActionDispatch::IntegrationTest
  test 'should route to employees index' do
    assert_routing({ method: 'get', path: '/api/v1/employees' }, { controller: 'api/v1/employees', action: 'index' })
  end

  test 'should route to employee show' do
    assert_routing({ method: 'get', path: '/api/v1/employees/1' }, { controller: 'api/v1/employees', action: 'show', employee_id: '1' })
  end

  test 'should route to employee create' do
    assert_routing({ method: 'post', path: '/api/v1/employees' }, { controller: 'api/v1/employees', action: 'create' })
  end

  test 'should route to employee update' do
    assert_routing({ method: 'put', path: '/api/v1/employees/1' }, { controller: 'api/v1/employees', action: 'update', employee_id: '1' })
  end

  test 'should route to employee destroy' do
    assert_routing({ method: 'delete', path: '/api/v1/employees/1' }, { controller: 'api/v1/employees', action: 'destroy', employee_id: '1' })
  end
end
