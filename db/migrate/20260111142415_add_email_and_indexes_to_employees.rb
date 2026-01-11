class AddEmailAndIndexesToEmployees < ActiveRecord::Migration[8.1]
  def change
    add_column :employees, :email, :string, limit: 255

    add_index :employees, :email, unique: true, where: 'email IS NOT NULL'
    add_index :employees, :country
    add_index :employees, :salary
  end
end
