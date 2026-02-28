require "rails_helper"

RSpec.describe "PlantFamilies", type: :request do
  describe "GET /plant_families/:id" do
    it "returns success" do
      family = create(:plant_family, name: "Solanaceae", name_language: :la)
      get plant_family_path(family)
      expect(response).to have_http_status(:success)
    end

    it "displays family info and plants" do
      family = create(:plant_family, name: "Solanaceae", name_language: :la)
      family.update(description: "Nightshade family", rotation_notes: "3-year rotation")
      create(:plant, plant_family: family, name: "Tomato", name_language: :en)

      get plant_family_path(family)
      expect(response.body).to include("Solanaceae")
      expect(response.body).to include("Nightshade family")
      expect(response.body).to include("Tomato")
    end
  end

  describe "GET /plant_families/:id/edit" do
    it "returns success" do
      family = create(:plant_family, name: "Solanaceae", name_language: :la)
      get edit_plant_family_path(family)
      expect(response).to have_http_status(:success)
    end
  end

  describe "PATCH /plant_families/:id" do
    it "updates the family" do
      family = create(:plant_family, name: "Solanaceae", name_language: :la)
      patch plant_family_path(family), params: { plant_family: { description: "Nightshade family" } }
      expect(family.reload.description).to eq("Nightshade family")
      expect(response).to redirect_to(plant_family_path(family))
    end
  end
end
