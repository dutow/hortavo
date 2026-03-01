require "rails_helper"

RSpec.describe "Plant tag filtering", type: :request do
  describe "GET /plants with tag filters" do
    it "filters plants by a single tag" do
      herb_tag = Tag.create!(name: "herb")
      veggie_tag = Tag.create!(name: "vegetable")

      basil = create(:plant, name: "Basil")
      PlantTag.create!(plant: basil, tag: herb_tag)

      tomato = create(:plant, name: "Tomato")
      PlantTag.create!(plant: tomato, tag: veggie_tag)

      get plants_path, params: { tag: "herb" }
      expect(response.body).to include("Basil")
      expect(response.body).not_to include("Tomato")
    end

    it "filters plants by multiple tags (AND logic)" do
      annual_tag = Tag.create!(name: "annual")
      veggie_tag = Tag.create!(name: "vegetable")
      herb_tag = Tag.create!(name: "herb")

      tomato = create(:plant, name: "Tomato")
      PlantTag.create!(plant: tomato, tag: annual_tag)
      PlantTag.create!(plant: tomato, tag: veggie_tag)

      basil = create(:plant, name: "Basil")
      PlantTag.create!(plant: basil, tag: annual_tag)
      PlantTag.create!(plant: basil, tag: herb_tag)

      get plants_path, params: { tag: "annual,vegetable" }
      expect(response.body).to include("Tomato")
      expect(response.body).not_to include("Basil")
    end

    it "combines tag filter with text search" do
      veggie_tag = Tag.create!(name: "vegetable")

      tomato = create(:plant, name: "Tomato")
      PlantTag.create!(plant: tomato, tag: veggie_tag)

      cucumber = create(:plant, name: "Cucumber")
      PlantTag.create!(plant: cucumber, tag: veggie_tag)

      get plants_path, params: { tag: "vegetable", q: "tomato" }
      expect(response.body).to include("Tomato")
      expect(response.body).not_to include("Cucumber")
    end
  end
end
