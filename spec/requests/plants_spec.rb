require "rails_helper"

RSpec.describe "Plants", type: :request do
  describe "GET /plants" do
    it "returns success" do
      get plants_path
      expect(response).to have_http_status(:success)
    end

    it "displays plants grouped by family" do
      family = create(:plant_family, name: "Solanaceae", name_language: :la)
      create(:plant, plant_family: family, name: "Tomato", name_language: :en)

      get plants_path
      expect(response.body).to include("Solanaceae")
      expect(response.body).to include("Tomato")
    end

    it "filters by search query" do
      create(:plant, name: "Tomato", name_language: :en)
      create(:plant, name: "Cucumber", name_language: :en)

      get plants_path, params: { q: "tomato" }
      expect(response.body).to include("Tomato")
      expect(response.body).not_to include("Cucumber")
    end

    it "shows empty state when no plants exist" do
      get plants_path
      expect(response.body).to include("No plants found")
    end
  end

  describe "GET /plants/:id" do
    it "returns success" do
      plant = create(:plant, name: "Tomato", name_language: :en)
      get plant_path(plant)
      expect(response).to have_http_status(:success)
    end

    it "displays plant details" do
      family = create(:plant_family, name: "Solanaceae", name_language: :la)
      plant = create(:plant,
        plant_family: family,
        name: "Tomato",
        name_language: :en,
        sun_requirement: :full_sun,
        water_requirement: :medium,
        days_to_maturity: 75,
        indoor_sow_months: [2, 3, 4]
      )

      get plant_path(plant)
      expect(response.body).to include("Tomato")
      expect(response.body).to include("Solanaceae")
      expect(response.body).to include("Full sun")
    end

    it "displays varieties" do
      plant = create(:plant, name: "Tomato", name_language: :en)
      create(:variety, plant: plant, name: "San Marzano", name_language: :en)

      get plant_path(plant)
      expect(response.body).to include("San Marzano")
    end
  end

  describe "GET /plants/new" do
    it "returns success" do
      get new_plant_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /plants" do
    it "creates a plant with a name" do
      family = create(:plant_family)
      expect {
        post plants_path, params: {
          plant: {
            plant_family_id: family.id,
            sun_requirement: "full_sun",
            name: "Tomato",
            name_language: "en"
          }
        }
      }.to change(Plant, :count).by(1)
        .and change(PlantName, :count).by(1)

      plant = Plant.last
      expect(plant.display_name(:en)).to eq("Tomato")
      expect(response).to redirect_to(plant_path(plant))
    end

    it "creates a new family when family_name is provided" do
      expect {
        post plants_path, params: {
          plant: {
            family_name: "Solanaceae",
            family_name_language: "la",
            sun_requirement: "full_sun",
            name: "Tomato",
            name_language: "en"
          }
        }
      }.to change(PlantFamily, :count).by(1)
        .and change(Plant, :count).by(1)
    end

    it "re-renders form on invalid input" do
      post plants_path, params: { plant: { name: "Tomato", name_language: "en" } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "GET /plants/:id/edit" do
    it "returns success" do
      plant = create(:plant, name: "Tomato", name_language: :en)
      get edit_plant_path(plant)
      expect(response).to have_http_status(:success)
    end
  end

  describe "PATCH /plants/:id" do
    it "updates the plant" do
      plant = create(:plant, name: "Tomato", name_language: :en, days_to_maturity: 75)
      patch plant_path(plant), params: { plant: { days_to_maturity: 80 } }
      expect(plant.reload.days_to_maturity).to eq(80)
      expect(response).to redirect_to(plant_path(plant))
    end
  end

  describe "GET /plants/search" do
    it "returns matching plants" do
      create(:plant, name: "Tomato", name_language: :en)
      get search_plants_path, params: { q: "tomato" }
      expect(response).to have_http_status(:success)
      expect(response.body).to include("Tomato")
    end

    it "returns matching varieties" do
      plant = create(:plant, name: "Tomato", name_language: :en)
      create(:variety, plant: plant, name: "San Marzano", name_language: :en)
      get search_plants_path, params: { q: "marzano" }
      expect(response.body).to include("San Marzano")
      expect(response.body).to include("Tomato")
    end

    it "shows create option when no match" do
      get search_plants_path, params: { q: "cucumber" }
      expect(response.body).to include("Create new plant")
    end

    it "returns prompt without query" do
      get search_plants_path
      expect(response).to have_http_status(:success)
    end
  end
end
