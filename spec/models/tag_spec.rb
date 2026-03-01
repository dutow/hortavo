require "rails_helper"

RSpec.describe Tag, type: :model do
  describe "validations" do
    it "requires name" do
      tag = Tag.new
      expect(tag).not_to be_valid
      expect(tag.errors[:name]).to be_present
    end

    it "enforces uniqueness on name" do
      Tag.create!(name: "herb")
      duplicate = Tag.new(name: "herb")
      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:name]).to be_present
    end

    it "enforces case-insensitive uniqueness" do
      Tag.create!(name: "herb")
      duplicate = Tag.new(name: "Herb")
      expect(duplicate).not_to be_valid
    end
  end

  describe "associations" do
    it "has many plants through plant_tags" do
      tag = Tag.create!(name: "vegetable")
      plant = create(:plant)
      PlantTag.create!(tag: tag, plant: plant)
      expect(tag.plants).to include(plant)
    end
  end
end
