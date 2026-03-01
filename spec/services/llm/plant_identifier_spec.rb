require "rails_helper"

RSpec.describe Llm::PlantIdentifier do
  let(:client) { instance_double(Llm::Client) }
  subject { described_class.new(client: client) }

  describe "#identify" do
    it "returns identification data for a known plant variety" do
      fixture = JSON.parse(File.read(Rails.root.join("spec/fixtures/llm/identification_cucumber_black_beauty.json")))
      allow(client).to receive(:ask_with_schema).and_return(fixture)

      result = subject.identify("Cucumber Black Beauty")

      expect(result[:family]).to eq({ "en" => "Cucurbitaceae", "pt" => "Cucurbitáceas", "hu" => "Tökfélék", "la" => "Cucurbitaceae" })
      expect(result[:plant]).to eq({ "en" => "Cucumber", "pt" => "Pepino", "hu" => "Uborka", "la" => "Cucumis sativus" })
      expect(result[:variety]).to eq({ "en" => "Black Beauty", "pt" => nil, "hu" => nil })
      expect(result[:tags]).to eq(["fruit", "vine"])
    end

    it "includes existing tags in the prompt" do
      Tag.find_or_create_by!(name: "herb")
      Tag.find_or_create_by!(name: "root")

      fixture = JSON.parse(File.read(Rails.root.join("spec/fixtures/llm/identification_cucumber_black_beauty.json")))
      allow(client).to receive(:ask_with_schema).and_return(fixture)

      subject.identify("Cucumber Black Beauty")

      expect(client).to have_received(:ask_with_schema).with(
        hash_including(system_prompt: a_string_including("herb", "root"))
      )
    end

    it "returns nil identification for unknown plants" do
      fixture = JSON.parse(File.read(Rails.root.join("spec/fixtures/llm/identification_unknown_plant.json")))
      allow(client).to receive(:ask_with_schema).and_return(fixture)

      result = subject.identify("Xyzzy Florb")

      expect(result[:error]).to be_nil
      expect(result[:family]["en"]).to be_nil
      expect(result[:plant]["en"]).to be_nil
    end

    it "returns an error when the variety doesn't belong to the stated plant" do
      fixture = JSON.parse(File.read(Rails.root.join("spec/fixtures/llm/identification_wrong_variety.json")))
      allow(client).to receive(:ask_with_schema).and_return(fixture)

      result = subject.identify("Cucumber Black Beauty")

      expect(result[:error]).to include("courgette/zucchini")
      expect(result[:plant]["en"]).to be_nil
    end

    it "returns no error for a valid identification" do
      fixture = JSON.parse(File.read(Rails.root.join("spec/fixtures/llm/identification_cucumber_black_beauty.json")))
      allow(client).to receive(:ask_with_schema).and_return(fixture)

      result = subject.identify("Courgette Black Beauty")

      expect(result[:error]).to be_nil
    end
  end
end
