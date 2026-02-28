require "rails_helper"

RSpec.describe CompanionPlanting, type: :model do
  describe "validations" do
    it "requires plant" do
      cp = CompanionPlanting.new(companion_name: "Basil", relationship: :good)
      expect(cp).not_to be_valid
      expect(cp.errors[:plant]).to be_present
    end

    it "requires companion_name" do
      cp = build(:companion_planting, companion_name: nil)
      expect(cp).not_to be_valid
      expect(cp.errors[:companion_name]).to be_present
    end

    it "requires relationship" do
      cp = CompanionPlanting.new(
        plant: create(:plant),
        companion_name: "Basil"
      )
      expect(cp).not_to be_valid
      expect(cp.errors[:relationship]).to be_present
    end

    it "rejects invalid relationship values" do
      expect { build(:companion_planting, relationship: :neutral) }.to raise_error(ArgumentError)
    end

    it "enforces uniqueness on plant_id + companion_name" do
      plant = create(:plant)
      create(:companion_planting, plant: plant, companion_name: "Basil")
      duplicate = build(:companion_planting, plant: plant, companion_name: "Basil")
      expect(duplicate).not_to be_valid
    end
  end

  describe "associations" do
    it "belongs to plant" do
      cp = create(:companion_planting)
      expect(cp.plant).to be_a(Plant)
    end

    it "optionally belongs to companion_plant" do
      target = create(:plant, name: "Basil")
      cp = create(:companion_planting, companion_plant: target)
      expect(cp.companion_plant).to eq(target)
    end

    it "allows nil companion_plant (placeholder)" do
      cp = create(:companion_planting, companion_plant: nil)
      expect(cp.companion_plant).to be_nil
    end
  end

  describe "enum" do
    it "accepts good relationship" do
      cp = create(:companion_planting, relationship: :good)
      expect(cp).to be_relationship_good
    end

    it "accepts bad relationship" do
      cp = create(:companion_planting, relationship: :bad)
      expect(cp).to be_relationship_bad
    end
  end

  describe "#resolved?" do
    it "returns true when companion_plant_id is set" do
      cp = create(:companion_planting, companion_plant: create(:plant))
      expect(cp).to be_resolved
    end

    it "returns false when companion_plant_id is nil" do
      cp = create(:companion_planting, companion_plant: nil)
      expect(cp).not_to be_resolved
    end
  end
end
