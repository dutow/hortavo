require "rails_helper"

RSpec.describe VarietyCreator do
  let(:client) { instance_double(Llm::Client) }
  let(:identifier) { instance_double(Llm::PlantIdentifier) }
  let(:populator) { instance_double(Llm::PlantPopulator) }
  let(:validator) { Llm::ResponseValidator.new }

  subject { described_class.new(identifier: identifier, populator: populator, validator: validator) }

  let(:identification_result) do
    {
      family: { "en" => "Cucurbitaceae", "pt" => "Cucurbitáceas", "la" => "Cucurbitaceae" },
      plant: { "en" => "Cucumber", "pt" => "Pepino", "la" => "Cucumis sativus" },
      variety: { "en" => "Black Beauty", "pt" => nil },
      tags: ["fruit", "vine"]
    }
  end

  let(:populate_all_new_result) do
    JSON.parse(File.read(Rails.root.join("spec/fixtures/llm/populate_cucumber_black_beauty_all_new.json")))
      .transform_keys(&:to_sym)
  end

  let(:populate_plant_exists_result) do
    result = JSON.parse(File.read(Rails.root.join("spec/fixtures/llm/populate_cucumber_black_beauty_plant_exists.json")))
    { family: nil, plant: nil, variety: result["variety"] }
  end

  describe "#create" do
    context "when everything is new" do
      before do
        allow(identifier).to receive(:identify).and_return(identification_result)
        allow(populator).to receive(:populate).and_return(populate_all_new_result)
      end

      it "creates family, plant, and variety" do
        expect {
          subject.create("Cucumber Black Beauty")
        }.to change(PlantFamily, :count).by(1)
          .and change(Plant, :count).by(1)
          .and change(Variety, :count).by(1)
      end

      it "creates multi-language names for family" do
        result = subject.create("Cucumber Black Beauty")
        family = result[:family]
        expect(family.names.pluck(:language, :name)).to include(
          ["en", "Cucurbitaceae"],
          ["pt", "Cucurbitáceas"]
        )
      end

      it "creates multi-language names for plant" do
        result = subject.create("Cucumber Black Beauty")
        plant = result[:plant]
        expect(plant.names.pluck(:language, :name)).to include(
          ["en", "Cucumber"],
          ["pt", "Pepino"]
        )
      end

      it "creates variety name" do
        result = subject.create("Cucumber Black Beauty")
        variety = result[:variety]
        expect(variety.display_name(:en)).to eq("Black Beauty")
      end

      it "creates tags" do
        result = subject.create("Cucumber Black Beauty")
        plant = result[:plant]
        expect(plant.tags.pluck(:name)).to contain_exactly("fruit", "vine")
      end

      it "creates companion plantings" do
        result = subject.create("Cucumber Black Beauty")
        plant = result[:plant]
        expect(plant.companion_plantings.count).to eq(3)
        expect(plant.companion_plantings.find_by(companion_name: "Beans").relationship).to eq("good")
      end

      it "creates succession plantings" do
        result = subject.create("Cucumber Black Beauty")
        plant = result[:plant]
        expect(plant.succession_plantings.count).to eq(2)
      end

      it "only stores variety overrides (fields that differ from plant)" do
        result = subject.create("Cucumber Black Beauty")
        variety = result[:variety]
        # spacing_cm differs: plant=45, variety=30
        expect(variety.spacing_cm).to eq(30)
        # days_to_maturity differs: plant=55, variety=50
        expect(variety.days_to_maturity).to eq(50)
        # sun_requirement is the same: both full_sun → should be nil (inherited)
        expect(variety.read_attribute(:sun_requirement)).to be_nil
      end

      it "sets variety description even when plant has one" do
        result = subject.create("Cucumber Black Beauty")
        expect(result[:variety].description).to be_present
      end
    end

    context "when plant already exists" do
      let!(:family) { create(:plant_family, name: "Cucurbitaceae", name_language: :en) }
      let!(:plant) { create(:plant, plant_family: family, name: "Cucumber", name_language: :en, spacing_cm: 45, days_to_maturity: 55) }

      before do
        allow(identifier).to receive(:identify).and_return(identification_result)
        allow(populator).to receive(:populate).and_return(populate_plant_exists_result)
      end

      it "does not create a new family or plant" do
        expect {
          subject.create("Cucumber Black Beauty")
        }.to change(PlantFamily, :count).by(0)
          .and change(Plant, :count).by(0)
          .and change(Variety, :count).by(1)
      end

      it "creates the variety under the existing plant" do
        result = subject.create("Cucumber Black Beauty")
        expect(result[:variety].plant).to eq(plant)
        expect(result[:family]).to eq(family)
        expect(result[:plant]).to eq(plant)
      end

      it "passes existing plant to populator" do
        subject.create("Cucumber Black Beauty")
        expect(populator).to have_received(:populate).with(
          hash_including(existing_plant: plant)
        )
      end
    end

    context "when LLM returns unknown plant" do
      before do
        null_identification = {
          error: nil,
          family: { "en" => nil },
          plant: { "en" => nil },
          variety: { "en" => nil },
          tags: []
        }
        allow(identifier).to receive(:identify).and_return(null_identification)
      end

      it "returns an error result" do
        result = subject.create("Xyzzy Florb")
        expect(result[:error]).to include("could not identify")
      end
    end

    context "when LLM rejects the variety-plant combination" do
      before do
        rejection = {
          error: "'Black Beauty' is a courgette/zucchini variety, not a cucumber variety.",
          family: { "en" => nil },
          plant: { "en" => nil },
          variety: { "en" => nil },
          tags: []
        }
        allow(identifier).to receive(:identify).and_return(rejection)
      end

      it "returns the LLM's error message" do
        result = subject.create("Cucumber Black Beauty")
        expect(result[:error]).to include("courgette/zucchini")
      end

      it "does not create any records" do
        expect {
          subject.create("Cucumber Black Beauty")
        }.to change(PlantFamily, :count).by(0)
          .and change(Plant, :count).by(0)
          .and change(Variety, :count).by(0)
      end
    end

    context "when LLM raises an error" do
      before do
        allow(identifier).to receive(:identify).and_raise(Llm::Error, "API rate limited")
      end

      it "returns an error result" do
        result = subject.create("Cucumber Black Beauty")
        expect(result[:error]).to eq("LLM error: API rate limited")
      end
    end
  end
end
