require "rails_helper"

RSpec.describe Variety, type: :model do
  describe "associations" do
    it "requires plant" do
      variety = Variety.new
      expect(variety).not_to be_valid
      expect(variety.errors[:plant]).to be_present
    end

    it "belongs to plant" do
      plant = create(:plant, name: "Tomato")
      variety = create(:variety, plant: plant)

      expect(variety.plant).to eq(plant)
    end

    it "has_one plant_family through plant" do
      family = create(:plant_family, name: "Nightshades")
      plant = create(:plant, plant_family: family)
      variety = create(:variety, plant: plant)

      expect(variety.plant_family).to eq(family)
    end

    it "has many names" do
      variety = create(:variety, name: "Roma")
      variety.names.create!(language: :pt, name: "Roma PT")

      expect(variety.names.count).to eq(2)
    end

    it "destroys associated names when destroyed" do
      variety = create(:variety, name: "Roma")
      expect { variety.destroy! }.to change(VarietyName, :count).by(-1)
    end
  end

  describe "effective_* methods" do
    let(:plant) do
      create(:plant,
        days_to_germination_min: 5,
        days_to_germination_max: 10,
        days_to_maturity: 80,
        spacing_cm: 60,
        row_spacing_cm: 90,
        frost_tolerant: true,
        direct_sow: true,
        indoor_start: false,
        indoor_sow_months: [3, 4, 5],
        harvest_months: [7, 8, 9],
        sun_requirement: "full_sun",
        sowing_depth_cm: 1.5,
        days_to_transplant: 30
      )
    end

    it "inherits from plant when variety value is nil" do
      variety = create(:variety, plant: plant)

      expect(variety.effective_days_to_germination_min).to eq(5)
      expect(variety.effective_days_to_germination_max).to eq(10)
      expect(variety.effective_days_to_maturity).to eq(80)
      expect(variety.effective_spacing_cm).to eq(60)
      expect(variety.effective_row_spacing_cm).to eq(90)
    end

    it "uses variety value when present" do
      variety = create(:variety, plant: plant,
        days_to_germination_min: 7,
        days_to_germination_max: 12,
        days_to_maturity: 70,
        spacing_cm: 45,
        row_spacing_cm: 75
      )

      expect(variety.effective_days_to_germination_min).to eq(7)
      expect(variety.effective_days_to_germination_max).to eq(12)
      expect(variety.effective_days_to_maturity).to eq(70)
      expect(variety.effective_spacing_cm).to eq(45)
      expect(variety.effective_row_spacing_cm).to eq(75)
    end

    it "partially overrides (some fields from variety, some from plant)" do
      variety = create(:variety, plant: plant,
        days_to_maturity: 65,
        spacing_cm: 50
      )

      expect(variety.effective_days_to_germination_min).to eq(5)  # from plant
      expect(variety.effective_days_to_germination_max).to eq(10) # from plant
      expect(variety.effective_days_to_maturity).to eq(65)        # from variety
      expect(variety.effective_spacing_cm).to eq(50)              # from variety
      expect(variety.effective_row_spacing_cm).to eq(90)          # from plant
    end

    it "inherits boolean fields from plant when variety value is nil" do
      variety = create(:variety, plant: plant)

      expect(variety.effective_frost_tolerant).to eq(true)
      expect(variety.effective_direct_sow).to eq(true)
      expect(variety.effective_indoor_start).to eq(false)
    end

    it "uses variety boolean value when explicitly false" do
      variety = create(:variety, plant: plant, frost_tolerant: false, direct_sow: false)

      expect(variety.effective_frost_tolerant).to eq(false)
      expect(variety.effective_direct_sow).to eq(false)
    end

    it "inherits array fields from plant when variety value is nil" do
      variety = create(:variety, plant: plant)

      expect(variety.effective_indoor_sow_months).to eq([3, 4, 5])
      expect(variety.effective_harvest_months).to eq([7, 8, 9])
    end

    it "uses variety array value when explicitly empty" do
      variety = create(:variety, plant: plant, indoor_sow_months: [], harvest_months: [1, 2])

      expect(variety.effective_indoor_sow_months).to eq([])
      expect(variety.effective_harvest_months).to eq([1, 2])
    end

    it "inherits enum fields from plant when variety value is nil" do
      variety = create(:variety, plant: plant)

      expect(variety.effective_sun_requirement).to eq("full_sun")
    end

    it "inherits decimal and integer fields from plant when variety value is nil" do
      variety = create(:variety, plant: plant)

      expect(variety.effective_sowing_depth_cm).to eq(1.5)
      expect(variety.effective_days_to_transplant).to eq(30)
    end
  end

  describe "#overrides?" do
    let(:plant) { create(:plant, days_to_maturity: 80, spacing_cm: 60, frost_tolerant: true, indoor_sow_months: [3, 4, 5]) }

    it "returns true when variety has its own value" do
      variety = create(:variety, plant: plant, days_to_maturity: 70)

      expect(variety.overrides?(:days_to_maturity)).to be true
    end

    it "returns false when variety value is nil" do
      variety = create(:variety, plant: plant)

      expect(variety.overrides?(:days_to_maturity)).to be false
    end

    it "returns true when variety has explicit false for boolean" do
      variety = create(:variety, plant: plant, frost_tolerant: false)

      expect(variety.overrides?(:frost_tolerant)).to be true
    end

    it "returns true when variety has explicit empty array" do
      variety = create(:variety, plant: plant, indoor_sow_months: [])

      expect(variety.overrides?(:indoor_sow_months)).to be true
    end
  end

  describe "#display_name" do
    it "returns primary name for requested language" do
      variety = create(:variety)
      variety.names.create!(language: :en, name: "Roma")
      variety.names.create!(language: :pt, name: "Roma PT")

      expect(variety.display_name(:en)).to eq("Roma")
      expect(variety.display_name(:pt)).to eq("Roma PT")
    end

    it "returns 'Unnamed' when no names exist" do
      variety = create(:variety)
      expect(variety.display_name).to eq("Unnamed")
    end
  end
end
