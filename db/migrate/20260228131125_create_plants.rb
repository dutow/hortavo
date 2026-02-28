class CreatePlants < ActiveRecord::Migration[8.0]
  def change
    create_enum :sun_requirement, %w[full_sun partial_shade full_shade]
    create_enum :water_requirement, %w[low medium high]

    create_table :plants do |t|
      t.references :plant_family, null: false, foreign_key: true
      t.text :description

      # Growing requirements
      t.enum :sun_requirement, enum_type: :sun_requirement
      t.enum :water_requirement, enum_type: :water_requirement
      t.decimal :soil_ph_min
      t.decimal :soil_ph_max
      t.boolean :frost_tolerant, default: false
      t.integer :min_temperature
      t.integer :max_temperature
      t.integer :spacing_cm
      t.integer :row_spacing_cm

      # Sowing / pre-treatment
      t.decimal :sowing_depth_cm
      t.boolean :needs_light_to_germinate, default: false
      t.boolean :needs_soaking, default: false
      t.integer :soaking_hours
      t.boolean :needs_scarification, default: false
      t.text :scarification_notes
      t.boolean :needs_stratification, default: false
      t.integer :stratification_days
      t.boolean :direct_sow, default: true
      t.boolean :indoor_start, default: true
      t.integer :germination_temp_min
      t.integer :germination_temp_max

      # Calendar (PostgreSQL integer arrays)
      t.integer :indoor_sow_months, array: true, default: []
      t.integer :outdoor_sow_months, array: true, default: []
      t.integer :transplant_months, array: true, default: []
      t.integer :harvest_months, array: true, default: []

      # Typical timings
      t.integer :days_to_germination_min
      t.integer :days_to_germination_max
      t.integer :days_to_transplant
      t.integer :days_to_maturity

      t.timestamps
    end

    add_index :plants, :indoor_sow_months, using: :gin
    add_index :plants, :outdoor_sow_months, using: :gin
    add_index :plants, :transplant_months, using: :gin
    add_index :plants, :harvest_months, using: :gin
  end
end
