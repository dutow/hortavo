require "rails_helper"

RSpec.describe "Varieties", type: :request do
  describe "GET /plants/:plant_id/varieties/:id" do
    it "returns success" do
      plant = create(:plant, name: "Tomato", name_language: :en)
      variety = create(:variety, plant: plant, name: "San Marzano", name_language: :en)
      get plant_variety_path(plant, variety)
      expect(response).to have_http_status(:success)
    end

    it "shows inherited and overridden values" do
      plant = create(:plant, name: "Tomato", name_language: :en, days_to_maturity: 75, spacing_cm: 60)
      variety = create(:variety, plant: plant, name: "San Marzano", name_language: :en, days_to_maturity: 80)

      get plant_variety_path(plant, variety)
      expect(response.body).to include("San Marzano")
      expect(response.body).to include("80")
      expect(response.body).to include("60")
    end
  end

  describe "GET /plants/:plant_id/varieties/:id/edit" do
    it "returns success" do
      plant = create(:plant, name: "Tomato", name_language: :en)
      variety = create(:variety, plant: plant, name: "San Marzano", name_language: :en)
      get edit_plant_variety_path(plant, variety)
      expect(response).to have_http_status(:success)
    end
  end

  describe "PATCH /plants/:plant_id/varieties/:id" do
    it "updates the variety" do
      plant = create(:plant, name: "Tomato", name_language: :en)
      variety = create(:variety, plant: plant, name: "San Marzano", name_language: :en)
      patch plant_variety_path(plant, variety), params: { variety: { days_to_maturity: 85 } }
      expect(variety.reload.days_to_maturity).to eq(85)
      expect(response).to redirect_to(plant_variety_path(plant, variety))
    end
  end

  describe "GET /plants/:plant_id/varieties/new" do
    it "returns success" do
      plant = create(:plant, name: "Tomato", name_language: :en)
      get new_plant_variety_path(plant)
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /plants/:plant_id/varieties" do
    it "creates a variety with a name" do
      plant = create(:plant, name: "Tomato", name_language: :en)
      expect {
        post plant_varieties_path(plant), params: {
          variety: {
            name: "San Marzano",
            name_language: "en",
            days_to_maturity: 80
          }
        }
      }.to change(Variety, :count).by(1)

      variety = Variety.last
      expect(variety.display_name(:en)).to eq("San Marzano")
      expect(response).to redirect_to(plant_variety_path(plant, variety))
    end
  end
end
