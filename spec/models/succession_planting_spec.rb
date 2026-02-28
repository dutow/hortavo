require "rails_helper"

RSpec.describe SuccessionPlanting, type: :model do
  describe "validations" do
    it "requires plant" do
      sp = SuccessionPlanting.new(successor_name: "Lettuce")
      expect(sp).not_to be_valid
      expect(sp.errors[:plant]).to be_present
    end

    it "requires successor_name" do
      sp = build(:succession_planting, successor_name: nil)
      expect(sp).not_to be_valid
      expect(sp.errors[:successor_name]).to be_present
    end

    it "enforces uniqueness on plant_id + successor_name" do
      plant = create(:plant)
      create(:succession_planting, plant: plant, successor_name: "Lettuce")
      duplicate = build(:succession_planting, plant: plant, successor_name: "Lettuce")
      expect(duplicate).not_to be_valid
    end
  end

  describe "associations" do
    it "belongs to plant" do
      sp = create(:succession_planting)
      expect(sp.plant).to be_a(Plant)
    end

    it "optionally belongs to successor_plant" do
      target = create(:plant, name: "Lettuce")
      sp = create(:succession_planting, successor_plant: target)
      expect(sp.successor_plant).to eq(target)
    end

    it "allows nil successor_plant (placeholder)" do
      sp = create(:succession_planting, successor_plant: nil)
      expect(sp.successor_plant).to be_nil
    end
  end

  describe "#resolved?" do
    it "returns true when successor_plant_id is set" do
      sp = create(:succession_planting, successor_plant: create(:plant))
      expect(sp).to be_resolved
    end

    it "returns false when successor_plant_id is nil" do
      sp = create(:succession_planting, successor_plant: nil)
      expect(sp).not_to be_resolved
    end
  end
end
