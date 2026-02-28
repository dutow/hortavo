require "rails_helper"

RSpec.describe PlantName, type: :model do
  describe "validations" do
    it "requires plant" do
      name = PlantName.new(language: :en, name: "Tomato")
      expect(name).not_to be_valid
      expect(name.errors[:plant]).to be_present
    end

    it "requires language" do
      plant = create(:plant)
      name = PlantName.new(plant: plant, name: "Tomato")
      expect(name).not_to be_valid
      expect(name.errors[:language]).to be_present
    end

    it "requires name" do
      plant = create(:plant)
      name = PlantName.new(plant: plant, language: :en)
      expect(name).not_to be_valid
      expect(name.errors[:name]).to be_present
    end

    it "enforces uniqueness of name scoped to plant and language" do
      plant = create(:plant)
      create(:plant_name, plant: plant, language: :en, name: "Tomato")

      duplicate = PlantName.new(plant: plant, language: :en, name: "Tomato")
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:name]).to be_present
    end
  end

  describe "Nameable concern" do
    it "auto-sets is_primary on the first name for a language" do
      plant = create(:plant)
      name = plant.names.create!(language: :en, name: "Tomato")

      expect(name.is_primary).to be true
    end

    it "does not override existing primary" do
      plant = create(:plant)
      first_name = plant.names.create!(language: :en, name: "Tomato")
      second_name = plant.names.create!(language: :en, name: "Love Apple")

      expect(first_name.reload.is_primary).to be true
      expect(second_name.reload.is_primary).to be false
    end

    it "sets primary independently per language" do
      plant = create(:plant)
      en_name = plant.names.create!(language: :en, name: "Tomato")
      pt_name = plant.names.create!(language: :pt, name: "Tomate")

      expect(en_name.is_primary).to be true
      expect(pt_name.is_primary).to be true
    end
  end
end
