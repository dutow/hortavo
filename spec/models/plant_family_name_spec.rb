require "rails_helper"

RSpec.describe PlantFamilyName, type: :model do
  describe "validations" do
    it "requires plant_family" do
      name = PlantFamilyName.new(language: :en, name: "Nightshades")
      expect(name).not_to be_valid
      expect(name.errors[:plant_family]).to be_present
    end

    it "requires language" do
      family = create(:plant_family)
      name = PlantFamilyName.new(plant_family: family, name: "Nightshades")
      expect(name).not_to be_valid
      expect(name.errors[:language]).to be_present
    end

    it "requires name" do
      family = create(:plant_family)
      name = PlantFamilyName.new(plant_family: family, language: :en)
      expect(name).not_to be_valid
      expect(name.errors[:name]).to be_present
    end

    it "enforces uniqueness of name scoped to plant_family and language" do
      family = create(:plant_family)
      create(:plant_family_name, plant_family: family, language: :en, name: "Nightshades")

      duplicate = PlantFamilyName.new(plant_family: family, language: :en, name: "Nightshades")
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:name]).to be_present
    end

    it "allows the same name in different languages" do
      family = create(:plant_family)
      create(:plant_family_name, plant_family: family, language: :en, name: "Nightshades")

      different_lang = PlantFamilyName.new(plant_family: family, language: :pt, name: "Nightshades")
      expect(different_lang).to be_valid
    end
  end

  describe "Nameable concern" do
    it "auto-sets is_primary on the first name for a language" do
      family = create(:plant_family)
      name = family.names.create!(language: :en, name: "Nightshades")

      expect(name.is_primary).to be true
    end

    it "does not override existing primary" do
      family = create(:plant_family)
      first_name = family.names.create!(language: :en, name: "Nightshades")
      second_name = family.names.create!(language: :en, name: "Solanaceae")

      expect(first_name.reload.is_primary).to be true
      expect(second_name.reload.is_primary).to be false
    end

    it "sets primary independently per language" do
      family = create(:plant_family)
      en_name = family.names.create!(language: :en, name: "Nightshades")
      pt_name = family.names.create!(language: :pt, name: "Solanaceas")

      expect(en_name.is_primary).to be true
      expect(pt_name.is_primary).to be true
    end

    it "does not auto-set if is_primary is already true" do
      family = create(:plant_family)
      name = family.names.create!(language: :en, name: "Nightshades", is_primary: true)

      expect(name.is_primary).to be true
    end
  end
end
