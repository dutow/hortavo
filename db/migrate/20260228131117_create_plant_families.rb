class CreatePlantFamilies < ActiveRecord::Migration[8.0]
  def change
    create_table :plant_families do |t|
      t.text :description
      t.text :rotation_notes
      t.timestamps
    end
  end
end
