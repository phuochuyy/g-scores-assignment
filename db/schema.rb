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

ActiveRecord::Schema[8.1].define(version: 2026_12_13_000001) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "students", force: :cascade do |t|
    t.string "registration_number", null: false
    t.decimal "math", precision: 4, scale: 2
    t.decimal "literature", precision: 4, scale: 2
    t.decimal "foreign_language", precision: 4, scale: 2
    t.decimal "physics", precision: 4, scale: 2
    t.decimal "chemistry", precision: 4, scale: 2
    t.decimal "biology", precision: 4, scale: 2
    t.decimal "history", precision: 4, scale: 2
    t.decimal "geography", precision: 4, scale: 2
    t.decimal "civic_education", precision: 4, scale: 2
    t.string "foreign_language_code"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "(((math + physics) + chemistry)) DESC", name: "index_students_on_group_a_total", where: "((math IS NOT NULL) AND (physics IS NOT NULL) AND (chemistry IS NOT NULL))"
    t.index ["registration_number"], name: "index_students_on_registration_number", unique: true
    t.check_constraint "biology IS NULL OR biology >= 0::numeric AND biology <= 10::numeric", name: "students_biology_range"
    t.check_constraint "chemistry IS NULL OR chemistry >= 0::numeric AND chemistry <= 10::numeric", name: "students_chemistry_range"
    t.check_constraint "civic_education IS NULL OR civic_education >= 0::numeric AND civic_education <= 10::numeric", name: "students_civic_education_range"
    t.check_constraint "foreign_language IS NULL OR foreign_language >= 0::numeric AND foreign_language <= 10::numeric", name: "students_foreign_language_range"
    t.check_constraint "geography IS NULL OR geography >= 0::numeric AND geography <= 10::numeric", name: "students_geography_range"
    t.check_constraint "history IS NULL OR history >= 0::numeric AND history <= 10::numeric", name: "students_history_range"
    t.check_constraint "literature IS NULL OR literature >= 0::numeric AND literature <= 10::numeric", name: "students_literature_range"
    t.check_constraint "math IS NULL OR math >= 0::numeric AND math <= 10::numeric", name: "students_math_range"
    t.check_constraint "physics IS NULL OR physics >= 0::numeric AND physics <= 10::numeric", name: "students_physics_range"
    t.check_constraint "registration_number::text ~ '^[0-9]{8}$'::text", name: "students_registration_number_format"
  end
end
