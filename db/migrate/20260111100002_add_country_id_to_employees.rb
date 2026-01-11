class AddCountryIdToEmployees < ActiveRecord::Migration[8.1]
  def up
    add_reference :employees, :country, foreign_key: true

    # Migrate existing country string data to country_id
    # This requires countries to be seeded first
    execute <<-SQL
      UPDATE employees
      SET country_id = (
        SELECT id FROM countries WHERE countries.name = employees.country
      )
      WHERE EXISTS (
        SELECT 1 FROM countries WHERE countries.name = employees.country
      )
    SQL

    # Remove the old country column
    remove_index :employees, :country
    remove_column :employees, :country
  end

  def down
    add_column :employees, :country, :string
    add_index :employees, :country

    # Migrate country_id back to country string
    execute <<-SQL
      UPDATE employees
      SET country = (
        SELECT name FROM countries WHERE countries.id = employees.country_id
      )
    SQL

    remove_reference :employees, :country, foreign_key: true
  end
end
