require "rails_helper"

RSpec.describe Llm::PlantPopulator do
  let(:client) { instance_double(Llm::Client) }
  subject { described_class.new(client: client) }

  let(:identification) do
    {
      family: { "en" => "Cucurbitaceae" },
      plant: { "en" => "Cucumber" },
      variety: { "en" => "Black Beauty" },
      tags: ["fruit"]
    }
  end

  describe "#populate" do
    context "when everything is new (no existing plant)" do
      it "returns family, plant, and variety data" do
        fixture = JSON.parse(File.read(Rails.root.join("spec/fixtures/llm/populate_cucumber_black_beauty_all_new.json")))
        allow(client).to receive(:ask_with_schema).and_return(fixture)

        result = subject.populate(identification: identification, existing_plant: nil)

        expect(result[:family]["description"]).to be_present
        expect(result[:plant]["sun_requirement"]).to eq("full_sun")
        expect(result[:plant]["companions"]).to be_an(Array)
        expect(result[:variety]["spacing_cm"]).to eq(30)
      end

      it "includes family and plant sections in the prompt context" do
        fixture = JSON.parse(File.read(Rails.root.join("spec/fixtures/llm/populate_cucumber_black_beauty_all_new.json")))
        allow(client).to receive(:ask_with_schema).and_return(fixture)

        subject.populate(identification: identification, existing_plant: nil)

        expect(client).to have_received(:ask_with_schema).with(
          hash_including(user_prompt: a_string_including("Cucumber", "Black Beauty"))
        )
      end
    end

    context "when plant already exists" do
      it "returns only variety data" do
        fixture = JSON.parse(File.read(Rails.root.join("spec/fixtures/llm/populate_cucumber_black_beauty_plant_exists.json")))
        allow(client).to receive(:ask_with_schema).and_return(fixture)

        plant = create(:plant, name: "Cucumber", sun_requirement: :full_sun, spacing_cm: 45)
        result = subject.populate(identification: identification, existing_plant: plant)

        expect(result[:family]).to be_nil
        expect(result[:plant]).to be_nil
        expect(result[:variety]["spacing_cm"]).to eq(30)
      end

      it "includes existing plant data in the prompt" do
        fixture = JSON.parse(File.read(Rails.root.join("spec/fixtures/llm/populate_cucumber_black_beauty_plant_exists.json")))
        allow(client).to receive(:ask_with_schema).and_return(fixture)

        plant = create(:plant, name: "Cucumber", spacing_cm: 45, days_to_maturity: 55)
        subject.populate(identification: identification, existing_plant: plant)

        expect(client).to have_received(:ask_with_schema).with(
          hash_including(user_prompt: a_string_including("45", "55"))
        )
      end
    end
  end
end
