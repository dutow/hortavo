require "rails_helper"

RSpec.describe "Pages" do
  describe "GET /" do
    it "returns the welcome page" do
      get root_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Hortavo")
    end
  end

  describe "GET / (tag summary)" do
    it "shows tags with plant counts" do
      tag = Tag.create!(name: "herb")
      plant = create(:plant, name: "Basil")
      PlantTag.create!(plant: plant, tag: tag)

      get root_path
      expect(response.body).to include("herb")
    end

    it "does not show tags with no plants" do
      Tag.create!(name: "empty-tag")

      get root_path
      expect(response.body).not_to include("empty-tag")
    end
  end
end
