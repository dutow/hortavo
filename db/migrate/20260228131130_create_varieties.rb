class CreateVarieties < ActiveRecord::Migration[8.0]
  def change
    create_table :varieties do |t|
      t.references :plant, null: false, foreign_key: true
      t.text :description

      # All fields nullable — nil means inherit from Plant

      # Enums
      t.enum :sun_requirement, enum_type: "sun_requirement"
      t.enum :water_requirement, enum_type: "water_requirement"

      # Decimals
      t.decimal :soil_ph_min
      t.decimal :soil_ph_max
      t.decimal :sowing_depth_cm

      # Integers
      t.integer :days_to_germination_min
      t.integer :days_to_germination_max
      t.integer :days_to_maturity
      t.integer :days_to_transplant
      t.integer :spacing_cm
      t.integer :row_spacing_cm
      t.integer :min_temperature
      t.integer :max_temperature
      t.integer :germination_temp_min
      t.integer :germination_temp_max
      t.integer :soaking_hours
      t.integer :stratification_days

      # Booleans (nullable, NO default!)
      t.boolean :frost_tolerant
      t.boolean :needs_light_to_germinate
      t.boolean :needs_soaking
      t.boolean :needs_scarification
      t.boolean :needs_stratification
      t.boolean :direct_sow
      t.boolean :indoor_start

      # Text
      t.text :scarification_notes

      # Integer arrays (nullable, no default — nil means inherit)
      t.integer :indoor_sow_months, array: true
      t.integer :outdoor_sow_months, array: true
      t.integer :transplant_months, array: true
      t.integer :harvest_months, array: true

      t.timestamps
    end
  end
end
