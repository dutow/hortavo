require "rails_helper"

RSpec.describe "PlantNames", type: :request do
  let!(:plant) { create(:plant, name: "Tomato", name_language: :en) }

  describe "POST /plants/:plant_id/names" do
    it "creates a name" do
      expect {
        post plant_names_path(plant), params: { plant_name: { name: "Tomate", language: "pt" } }
      }.to change(PlantName, :count).by(1)
      expect(response).to redirect_to(edit_plant_path(plant))
    end

    it "redirects with alert on invalid name" do
      expect {
        post plant_names_path(plant), params: { plant_name: { name: "", language: "pt" } }
      }.not_to change(PlantName, :count)
      expect(response).to redirect_to(edit_plant_path(plant))
      expect(flash[:alert]).to be_present
    end
  end

  describe "DELETE /plants/:plant_id/names/:id" do
    it "removes a name" do
      name = plant.names.create!(name: "Love Apple", language: :en)
      expect {
        delete plant_name_path(plant, name)
      }.to change(PlantName, :count).by(-1)
      expect(response).to redirect_to(edit_plant_path(plant))
    end
  end

  describe "PATCH /plants/:plant_id/names/:id/set_primary" do
    it "sets the name as primary" do
      original = plant.names.first # "Tomato" - already primary
      new_name = plant.names.create!(name: "Love Apple", language: :en)
      patch set_primary_plant_name_path(plant, new_name)
      expect(new_name.reload.is_primary).to be true
      expect(original.reload.is_primary).to be false
    end
  end
end
