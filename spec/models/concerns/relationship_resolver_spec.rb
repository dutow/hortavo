require "rails_helper"

RSpec.describe "RelationshipResolver" do
  describe "auto-resolution on name creation" do
    it "resolves companion planting when matching name is added" do
      tomato = create(:plant, name: "Tomato")
      cp = create(:companion_planting, plant: tomato, companion_name: "Basil")
      expect(cp.companion_plant_id).to be_nil

      basil = create(:plant)
      basil.names.create!(language: :en, name: "Basil")

      expect(cp.reload.companion_plant_id).to eq(basil.id)
    end

    it "resolves succession planting when matching name is added" do
      tomato = create(:plant, name: "Tomato")
      sp = create(:succession_planting, plant: tomato, successor_name: "Lettuce")
      expect(sp.successor_plant_id).to be_nil

      lettuce = create(:plant)
      lettuce.names.create!(language: :en, name: "Lettuce")

      expect(sp.reload.successor_plant_id).to eq(lettuce.id)
    end

    it "matches case-insensitively" do
      tomato = create(:plant, name: "Tomato")
      cp = create(:companion_planting, plant: tomato, companion_name: "basil")

      basil = create(:plant)
      basil.names.create!(language: :en, name: "Basil")

      expect(cp.reload.companion_plant_id).to eq(basil.id)
    end

    it "matches across languages" do
      tomato = create(:plant, name: "Tomato")
      cp = create(:companion_planting, plant: tomato, companion_name: "Manjericão")

      basil = create(:plant)
      basil.names.create!(language: :pt, name: "Manjericão")

      expect(cp.reload.companion_plant_id).to eq(basil.id)
    end

    it "does not resolve when no name matches" do
      tomato = create(:plant, name: "Tomato")
      cp = create(:companion_planting, plant: tomato, companion_name: "Basil")

      create(:plant, name: "Cucumber")

      expect(cp.reload.companion_plant_id).to be_nil
    end

    it "does not re-resolve already resolved relationships" do
      tomato = create(:plant, name: "Tomato")
      basil1 = create(:plant, name: "Basil")
      cp = create(:companion_planting, plant: tomato, companion_plant: basil1, companion_name: "Basil")

      basil2 = create(:plant)
      basil2.names.create!(language: :en, name: "Basil")

      expect(cp.reload.companion_plant_id).to eq(basil1.id)
    end
  end

  describe "un-resolution on plant deletion" do
    it "nullifies companion_plant_id when target plant is destroyed" do
      tomato = create(:plant, name: "Tomato")
      basil = create(:plant, name: "Basil")
      cp = create(:companion_planting, plant: tomato, companion_plant: basil, companion_name: "Basil")

      basil.destroy!

      expect(cp.reload.companion_plant_id).to be_nil
      expect(cp.companion_name).to eq("Basil")
    end

    it "nullifies successor_plant_id when target plant is destroyed" do
      tomato = create(:plant, name: "Tomato")
      lettuce = create(:plant, name: "Lettuce")
      sp = create(:succession_planting, plant: tomato, successor_plant: lettuce, successor_name: "Lettuce")

      lettuce.destroy!

      expect(sp.reload.successor_plant_id).to be_nil
      expect(sp.successor_name).to eq("Lettuce")
    end
  end
end
