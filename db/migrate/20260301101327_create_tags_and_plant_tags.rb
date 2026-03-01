class CreateTagsAndPlantTags < ActiveRecord::Migration[8.0]
  def change
    create_table :tags do |t|
      t.string :name, null: false
      t.timestamps
    end

    add_index :tags, "LOWER(name)", unique: true, name: "index_tags_on_lower_name"

    create_table :plant_tags do |t|
      t.references :plant, null: false, foreign_key: true
      t.references :tag, null: false, foreign_key: true
      t.timestamps
    end

    add_index :plant_tags, [:plant_id, :tag_id], unique: true
  end
end
