require "rails_helper"

RSpec.describe PlantFamily, type: :model do
  describe "associations" do
    it "has many names" do
      family = create(:plant_family)
      name1 = family.names.create!(language: :en, name: "Nightshades")
      name2 = family.names.create!(language: :pt, name: "Solanaceas")

      expect(family.names).to contain_exactly(name1, name2)
    end

    it "destroys associated names when destroyed" do
      family = create(:plant_family, name: "Nightshades")
      expect { family.destroy! }.to change(PlantFamilyName, :count).by(-1)
    end
  end

  describe "#display_name" do
    it "returns primary name for requested language" do
      family = create(:plant_family)
      family.names.create!(language: :en, name: "Nightshades")
      family.names.create!(language: :pt, name: "Solanaceas")

      expect(family.display_name(:en)).to eq("Nightshades")
      expect(family.display_name(:pt)).to eq("Solanaceas")
    end

    it "falls back to any primary name" do
      family = create(:plant_family)
      family.names.create!(language: :pt, name: "Solanaceas")

      expect(family.display_name(:en)).to eq("Solanaceas")
    end

    it "returns 'Unnamed' when no names exist" do
      family = create(:plant_family)

      expect(family.display_name).to eq("Unnamed")
    end
  end
end
