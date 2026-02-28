class CreateCompanionPlantings < ActiveRecord::Migration[8.0]
  def change
    create_enum :companion_relationship, %w[good bad]

    create_table :companion_plantings do |t|
      t.references :plant, null: false, foreign_key: true
      t.references :companion_plant, null: true, foreign_key: { to_table: :plants }
      t.string :companion_name, null: false
      t.enum :relationship, enum_type: :companion_relationship, null: false
      t.text :notes
      t.timestamps
    end

    add_index :companion_plantings, [:plant_id, :companion_name], unique: true
  end
end
