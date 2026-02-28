class CreateSuccessionPlantings < ActiveRecord::Migration[8.0]
  def change
    create_table :succession_plantings do |t|
      t.references :plant, null: false, foreign_key: true
      t.references :successor_plant, null: true, foreign_key: { to_table: :plants }
      t.string :successor_name, null: false
      t.text :notes
      t.timestamps
    end

    add_index :succession_plantings, [:plant_id, :successor_name], unique: true
  end
end
