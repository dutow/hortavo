require "rails_helper"

RSpec.describe "PlantTags", type: :request do
  describe "POST /plants/:plant_id/plant_tags" do
    it "adds an existing tag to a plant" do
      plant = create(:plant, name: "Tomato")
      Tag.create!(name: "vegetable")

      expect {
        post plant_plant_tags_path(plant), params: { tag: { name: "vegetable" } }
      }.to change(PlantTag, :count).by(1)

      expect(response).to redirect_to(plant_path(plant))
      expect(plant.tags.pluck(:name)).to include("vegetable")
    end

    it "creates a new tag if it doesn't exist" do
      plant = create(:plant, name: "Tomato")

      expect {
        post plant_plant_tags_path(plant), params: { tag: { name: "nightshade" } }
      }.to change(Tag, :count).by(1)
        .and change(PlantTag, :count).by(1)
    end

    it "does not duplicate an already-assigned tag" do
      plant = create(:plant, name: "Tomato")
      tag = Tag.create!(name: "vegetable")
      PlantTag.create!(plant: plant, tag: tag)

      expect {
        post plant_plant_tags_path(plant), params: { tag: { name: "vegetable" } }
      }.not_to change(PlantTag, :count)

      expect(response).to redirect_to(plant_path(plant))
    end

    it "rejects blank tag name" do
      plant = create(:plant, name: "Tomato")

      expect {
        post plant_plant_tags_path(plant), params: { tag: { name: "" } }
      }.not_to change(PlantTag, :count)

      expect(response).to redirect_to(plant_path(plant))
    end
  end

  describe "DELETE /plants/:plant_id/plant_tags/:id" do
    it "removes the tag from the plant" do
      plant = create(:plant, name: "Tomato")
      tag = Tag.create!(name: "vegetable")
      plant_tag = PlantTag.create!(plant: plant, tag: tag)

      expect {
        delete plant_plant_tag_path(plant, plant_tag)
      }.to change(PlantTag, :count).by(-1)

      expect(response).to redirect_to(plant_path(plant))
    end
  end

  describe "GET /tags/autocomplete" do
    it "returns matching tags as JSON" do
      Tag.create!(name: "vegetable")
      Tag.create!(name: "herb")
      Tag.create!(name: "vertical-growing")

      get autocomplete_tags_path, params: { q: "ve" }
      expect(response).to have_http_status(:success)

      json = JSON.parse(response.body)
      names = json.map { |t| t["name"] }
      expect(names).to include("vegetable")
      expect(names).to include("vertical-growing")
      expect(names).not_to include("herb")
    end

    it "returns empty array for blank query" do
      get autocomplete_tags_path, params: { q: "" }
      json = JSON.parse(response.body)
      expect(json).to eq([])
    end
  end
end
