require "rails_helper"

RSpec.describe "LLM Varieties", type: :request do
  let(:creator) { instance_double(VarietyCreator) }

  before do
    allow(VarietyCreator).to receive(:new).and_return(creator)
  end

  describe "GET /llm_varieties/new" do
    it "returns success" do
      get new_llm_variety_path
      expect(response).to have_http_status(:success)
    end
  end

  describe "POST /llm_varieties" do
    context "when creation succeeds" do
      it "creates records and redirects to the variety show page" do
        family = create(:plant_family, name: "Cucurbitaceae")
        plant = create(:plant, plant_family: family, name: "Cucumber")
        variety = create(:variety, plant: plant, name: "Black Beauty")

        allow(creator).to receive(:create).and_return({
          family: family, plant: plant, variety: variety
        })

        post llm_varieties_path, params: { query: "Cucumber Black Beauty" }

        expect(response).to redirect_to(plant_variety_path(plant, variety))
        expect(flash[:notice]).to include("created")
      end
    end

    context "when LLM returns an error" do
      it "redirects back with an error message" do
        allow(creator).to receive(:create).and_return({
          error: "LLM could not identify 'Xyzzy' as a real plant or variety."
        })

        post llm_varieties_path, params: { query: "Xyzzy" }

        expect(response).to redirect_to(new_llm_variety_path)
        expect(flash[:alert]).to include("could not identify")
      end
    end

    context "when query is blank" do
      it "redirects back with error" do
        post llm_varieties_path, params: { query: "" }

        expect(response).to redirect_to(new_llm_variety_path)
        expect(flash[:alert]).to include("enter a plant")
      end
    end
  end
end
