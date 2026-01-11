class CreateCountries < ActiveRecord::Migration[8.1]
  def change
    create_table :countries do |t|
      t.string :code, null: false, limit: 3
      t.string :name, null: false, limit: 100
      t.decimal :tds_rate, null: false, precision: 5, scale: 2, default: 0.0

      t.timestamps
    end

    add_index :countries, :code, unique: true
    add_index :countries, :name, unique: true
  end
end
