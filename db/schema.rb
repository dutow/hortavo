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

ActiveRecord::Schema[8.0].define(version: 2026_03_01_101327) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  # Custom types defined in this database.
  # Note that some types may not work with other database engines. Be careful if changing database.
  create_enum "companion_relationship", ["good", "bad"]
  create_enum "language", ["pt", "en", "hu", "la"]
  create_enum "sun_requirement", ["full_sun", "partial_shade", "full_shade"]
  create_enum "water_requirement", ["low", "medium", "high"]

  create_table "companion_plantings", force: :cascade do |t|
    t.bigint "plant_id", null: false
    t.bigint "companion_plant_id"
    t.string "companion_name", null: false
    t.enum "relationship", null: false, enum_type: "companion_relationship"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["companion_plant_id"], name: "index_companion_plantings_on_companion_plant_id"
    t.index ["plant_id", "companion_name"], name: "index_companion_plantings_on_plant_id_and_companion_name", unique: true
    t.index ["plant_id"], name: "index_companion_plantings_on_plant_id"
  end

  create_table "plant_families", force: :cascade do |t|
    t.text "description"
    t.text "rotation_notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "plant_family_names", force: :cascade do |t|
    t.bigint "plant_family_id", null: false
    t.enum "language", null: false, enum_type: "language"
    t.string "name", null: false
    t.boolean "is_primary", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["plant_family_id", "language", "name"], name: "idx_family_names_unique", unique: true
    t.index ["plant_family_id", "language"], name: "idx_family_names_primary", unique: true, where: "(is_primary = true)"
    t.index ["plant_family_id"], name: "index_plant_family_names_on_plant_family_id"
  end

  create_table "plant_names", force: :cascade do |t|
    t.bigint "plant_id", null: false
    t.enum "language", null: false, enum_type: "language"
    t.string "name", null: false
    t.boolean "is_primary", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["plant_id", "language", "name"], name: "idx_plant_names_unique", unique: true
    t.index ["plant_id", "language"], name: "idx_plant_names_primary", unique: true, where: "(is_primary = true)"
    t.index ["plant_id"], name: "index_plant_names_on_plant_id"
  end

  create_table "plant_tags", force: :cascade do |t|
    t.bigint "plant_id", null: false
    t.bigint "tag_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["plant_id", "tag_id"], name: "index_plant_tags_on_plant_id_and_tag_id", unique: true
    t.index ["plant_id"], name: "index_plant_tags_on_plant_id"
    t.index ["tag_id"], name: "index_plant_tags_on_tag_id"
  end

  create_table "plants", force: :cascade do |t|
    t.bigint "plant_family_id", null: false
    t.text "description"
    t.enum "sun_requirement", enum_type: "sun_requirement"
    t.enum "water_requirement", enum_type: "water_requirement"
    t.decimal "soil_ph_min"
    t.decimal "soil_ph_max"
    t.boolean "frost_tolerant", default: false
    t.integer "min_temperature"
    t.integer "max_temperature"
    t.integer "spacing_cm"
    t.integer "row_spacing_cm"
    t.decimal "sowing_depth_cm"
    t.boolean "needs_light_to_germinate", default: false
    t.boolean "needs_soaking", default: false
    t.integer "soaking_hours"
    t.boolean "needs_scarification", default: false
    t.text "scarification_notes"
    t.boolean "needs_stratification", default: false
    t.integer "stratification_days"
    t.boolean "direct_sow", default: true
    t.boolean "indoor_start", default: true
    t.integer "germination_temp_min"
    t.integer "germination_temp_max"
    t.integer "indoor_sow_months", default: [], array: true
    t.integer "outdoor_sow_months", default: [], array: true
    t.integer "transplant_months", default: [], array: true
    t.integer "harvest_months", default: [], array: true
    t.integer "days_to_germination_min"
    t.integer "days_to_germination_max"
    t.integer "days_to_transplant"
    t.integer "days_to_maturity"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["harvest_months"], name: "index_plants_on_harvest_months", using: :gin
    t.index ["indoor_sow_months"], name: "index_plants_on_indoor_sow_months", using: :gin
    t.index ["outdoor_sow_months"], name: "index_plants_on_outdoor_sow_months", using: :gin
    t.index ["plant_family_id"], name: "index_plants_on_plant_family_id"
    t.index ["transplant_months"], name: "index_plants_on_transplant_months", using: :gin
  end

  create_table "succession_plantings", force: :cascade do |t|
    t.bigint "plant_id", null: false
    t.bigint "successor_plant_id"
    t.string "successor_name", null: false
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["plant_id", "successor_name"], name: "index_succession_plantings_on_plant_id_and_successor_name", unique: true
    t.index ["plant_id"], name: "index_succession_plantings_on_plant_id"
    t.index ["successor_plant_id"], name: "index_succession_plantings_on_successor_plant_id"
  end

  create_table "tags", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index "lower((name)::text)", name: "index_tags_on_lower_name", unique: true
  end

  create_table "varieties", force: :cascade do |t|
    t.bigint "plant_id", null: false
    t.text "description"
    t.enum "sun_requirement", enum_type: "sun_requirement"
    t.enum "water_requirement", enum_type: "water_requirement"
    t.decimal "soil_ph_min"
    t.decimal "soil_ph_max"
    t.decimal "sowing_depth_cm"
    t.integer "days_to_germination_min"
    t.integer "days_to_germination_max"
    t.integer "days_to_maturity"
    t.integer "days_to_transplant"
    t.integer "spacing_cm"
    t.integer "row_spacing_cm"
    t.integer "min_temperature"
    t.integer "max_temperature"
    t.integer "germination_temp_min"
    t.integer "germination_temp_max"
    t.integer "soaking_hours"
    t.integer "stratification_days"
    t.boolean "frost_tolerant"
    t.boolean "needs_light_to_germinate"
    t.boolean "needs_soaking"
    t.boolean "needs_scarification"
    t.boolean "needs_stratification"
    t.boolean "direct_sow"
    t.boolean "indoor_start"
    t.text "scarification_notes"
    t.integer "indoor_sow_months", array: true
    t.integer "outdoor_sow_months", array: true
    t.integer "transplant_months", array: true
    t.integer "harvest_months", array: true
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["plant_id"], name: "index_varieties_on_plant_id"
  end

  create_table "variety_names", force: :cascade do |t|
    t.bigint "variety_id", null: false
    t.enum "language", null: false, enum_type: "language"
    t.string "name", null: false
    t.boolean "is_primary", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["variety_id", "language", "name"], name: "idx_variety_names_unique", unique: true
    t.index ["variety_id", "language"], name: "idx_variety_names_primary", unique: true, where: "(is_primary = true)"
    t.index ["variety_id"], name: "index_variety_names_on_variety_id"
  end

  add_foreign_key "companion_plantings", "plants"
  add_foreign_key "companion_plantings", "plants", column: "companion_plant_id"
  add_foreign_key "plant_family_names", "plant_families"
  add_foreign_key "plant_names", "plants"
  add_foreign_key "plant_tags", "plants"
  add_foreign_key "plant_tags", "tags"
  add_foreign_key "plants", "plant_families"
  add_foreign_key "succession_plantings", "plants"
  add_foreign_key "succession_plantings", "plants", column: "successor_plant_id"
  add_foreign_key "varieties", "plants"
  add_foreign_key "variety_names", "varieties"
end
