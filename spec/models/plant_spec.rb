require "rails_helper"

RSpec.describe Plant, type: :model do
  describe "associations" do
    it "requires plant_family" do
      plant = Plant.new
      expect(plant).not_to be_valid
      expect(plant.errors[:plant_family]).to be_present
    end

    it "has many names" do
      plant = create(:plant, name: "Tomato")
      plant.names.create!(language: :pt, name: "Tomate")

      expect(plant.names.count).to eq(2)
    end

    it "has many varieties" do
      plant = create(:plant)
      expect(plant.varieties).to eq([])
    end

    it "destroys associated names when destroyed" do
      plant = create(:plant, name: "Tomato")
      expect { plant.destroy! }.to change(PlantName, :count).by(-1)
    end

    it "has many companion_plantings" do
      plant = create(:plant)
      create(:companion_planting, plant: plant, companion_name: "Basil")
      expect(plant.companion_plantings.count).to eq(1)
    end

    it "has many succession_plantings" do
      plant = create(:plant)
      create(:succession_planting, plant: plant, successor_name: "Lettuce")
      expect(plant.succession_plantings.count).to eq(1)
    end

    it "has many reverse_companion_plantings" do
      plant = create(:plant, name: "Basil")
      other = create(:plant, name: "Tomato")
      create(:companion_planting, plant: other, companion_plant: plant, companion_name: "Basil")
      expect(plant.reverse_companion_plantings.count).to eq(1)
    end

    it "has many reverse_succession_plantings" do
      plant = create(:plant, name: "Lettuce")
      other = create(:plant, name: "Tomato")
      create(:succession_planting, plant: other, successor_plant: plant, successor_name: "Lettuce")
      expect(plant.reverse_succession_plantings.count).to eq(1)
    end

    it "destroys associated companion_plantings when destroyed" do
      plant = create(:plant)
      create(:companion_planting, plant: plant, companion_name: "Basil")
      expect { plant.destroy! }.to change(CompanionPlanting, :count).by(-1)
    end

    it "destroys associated succession_plantings when destroyed" do
      plant = create(:plant)
      create(:succession_planting, plant: plant, successor_name: "Lettuce")
      expect { plant.destroy! }.to change(SuccessionPlanting, :count).by(-1)
    end

    it "has many tags through plant_tags" do
      plant = create(:plant)
      tag = Tag.create!(name: "vegetable")
      PlantTag.create!(plant: plant, tag: tag)
      expect(plant.tags).to include(tag)
    end

    it "destroys associated plant_tags when destroyed" do
      plant = create(:plant)
      tag = Tag.create!(name: "vegetable")
      PlantTag.create!(plant: plant, tag: tag)
      expect { plant.destroy! }.to change(PlantTag, :count).by(-1)
    end
  end

  describe "#display_name" do
    it "returns primary name for requested language" do
      plant = create(:plant)
      plant.names.create!(language: :en, name: "Tomato")
      plant.names.create!(language: :pt, name: "Tomate")

      expect(plant.display_name(:en)).to eq("Tomato")
      expect(plant.display_name(:pt)).to eq("Tomate")
    end

    it "falls back to any primary name" do
      plant = create(:plant)
      plant.names.create!(language: :pt, name: "Tomate")

      expect(plant.display_name(:en)).to eq("Tomate")
    end

    it "returns 'Unnamed' when no names exist" do
      plant = create(:plant)
      expect(plant.display_name).to eq("Unnamed")
    end
  end

  describe "calendar arrays" do
    it "stores and retrieves integer arrays" do
      plant = create(:plant)
      plant.update!(
        indoor_sow_months: [1, 2, 3],
        outdoor_sow_months: [4, 5],
        transplant_months: [5, 6],
        harvest_months: [7, 8, 9]
      )

      plant.reload
      expect(plant.indoor_sow_months).to eq([1, 2, 3])
      expect(plant.outdoor_sow_months).to eq([4, 5])
      expect(plant.transplant_months).to eq([5, 6])
      expect(plant.harvest_months).to eq([7, 8, 9])
    end

    it "defaults to empty arrays" do
      plant = create(:plant)
      expect(plant.indoor_sow_months).to eq([])
      expect(plant.outdoor_sow_months).to eq([])
      expect(plant.transplant_months).to eq([])
      expect(plant.harvest_months).to eq([])
    end
  end

  describe "enum fields" do
    it "accepts valid sun_requirement values" do
      plant = create(:plant, sun_requirement: :full_sun)
      expect(plant).to be_sun_requirement_full_sun

      plant.update!(sun_requirement: :partial_shade)
      expect(plant).to be_sun_requirement_partial_shade

      plant.update!(sun_requirement: :full_shade)
      expect(plant).to be_sun_requirement_full_shade
    end

    it "accepts valid water_requirement values" do
      plant = create(:plant, water_requirement: :low)
      expect(plant).to be_water_requirement_low

      plant.update!(water_requirement: :medium)
      expect(plant).to be_water_requirement_medium

      plant.update!(water_requirement: :high)
      expect(plant).to be_water_requirement_high
    end

    it "rejects invalid enum values" do
      expect { create(:plant, sun_requirement: :bogus) }.to raise_error(ArgumentError)
      expect { create(:plant, water_requirement: :bogus) }.to raise_error(ArgumentError)
    end
  end
end
