class CreateVarietyNames < ActiveRecord::Migration[8.0]
  def change
    create_table :variety_names do |t|
      t.references :variety, null: false, foreign_key: true
      t.enum :language, enum_type: :language, null: false
      t.string :name, null: false
      t.boolean :is_primary, default: false, null: false
      t.timestamps
    end

    add_index :variety_names, [:variety_id, :language, :name], unique: true, name: "idx_variety_names_unique"
    add_index :variety_names, [:variety_id, :language], unique: true, where: "is_primary = true", name: "idx_variety_names_primary"
  end
end
