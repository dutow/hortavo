class CreatePlantFamilyNames < ActiveRecord::Migration[8.0]
  def change
    create_enum :language, %w[pt en hu la]

    create_table :plant_family_names do |t|
      t.references :plant_family, null: false, foreign_key: true
      t.enum :language, enum_type: :language, null: false
      t.string :name, null: false
      t.boolean :is_primary, default: false, null: false
      t.timestamps
    end

    add_index :plant_family_names, [:plant_family_id, :language, :name], unique: true, name: "idx_family_names_unique"
    add_index :plant_family_names, [:plant_family_id, :language], unique: true, where: "is_primary = true", name: "idx_family_names_primary"
  end
end
