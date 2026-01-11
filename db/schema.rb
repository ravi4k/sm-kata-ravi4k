# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_01_11_142415) do
  create_table "countries", force: :cascade do |t|
    t.string "code", limit: 3, null: false
    t.datetime "created_at", null: false
    t.string "name", limit: 100, null: false
    t.decimal "tds_rate", precision: 5, scale: 2, default: "0.0", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_countries_on_code", unique: true
    t.index ["name"], name: "index_countries_on_name", unique: true
  end

  create_table "employees", force: :cascade do |t|
    t.integer "country_id"
    t.datetime "created_at", null: false
    t.string "email", limit: 255
    t.string "employee_id", null: false
    t.string "full_name", null: false
    t.string "job_title", null: false
    t.decimal "salary", precision: 10, scale: 2, null: false
    t.datetime "updated_at", null: false
    t.index ["country_id"], name: "index_employees_on_country_id"
    t.index ["email"], name: "index_employees_on_email", unique: true, where: "email IS NOT NULL"
    t.index ["employee_id"], name: "index_employees_on_employee_id", unique: true
    t.index ["salary"], name: "index_employees_on_salary"
  end

  add_foreign_key "employees", "countries"
end
