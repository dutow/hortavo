require "rails_helper"

RSpec.describe PlantTag, type: :model do
  describe "validations" do
    it "requires plant" do
      pt = PlantTag.new(tag: Tag.create!(name: "herb"))
      expect(pt).not_to be_valid
      expect(pt.errors[:plant]).to be_present
    end

    it "requires tag" do
      pt = PlantTag.new(plant: create(:plant))
      expect(pt).not_to be_valid
      expect(pt.errors[:tag]).to be_present
    end

    it "enforces uniqueness on plant_id + tag_id" do
      tag = Tag.create!(name: "herb")
      plant = create(:plant)
      PlantTag.create!(tag: tag, plant: plant)
      duplicate = PlantTag.new(tag: tag, plant: plant)
      expect(duplicate).not_to be_valid
    end
  end
end
