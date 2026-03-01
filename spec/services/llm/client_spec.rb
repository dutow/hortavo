require "rails_helper"

RSpec.describe Llm::Client do
  describe "#ask_with_schema" do
    it "sends a prompt to RubyLLM with the given schema and returns parsed content" do
      mock_message = instance_double(RubyLLM::Message, content: { "name" => "Tomato" })
      mock_chat = instance_double(RubyLLM::Chat)
      allow(RubyLLM).to receive(:chat).and_return(mock_chat)
      allow(mock_chat).to receive(:with_instructions).and_return(mock_chat)
      allow(mock_chat).to receive(:with_temperature).and_return(mock_chat)
      allow(mock_chat).to receive(:with_schema).and_return(mock_chat)
      allow(mock_chat).to receive(:ask).and_return(mock_message)

      client = described_class.new
      result = client.ask_with_schema(
        system_prompt: "You are a plant expert.",
        user_prompt: "Identify: Tomato Roma",
        schema: { type: "object", properties: { name: { type: "string" } } }
      )

      expect(result).to eq({ "name" => "Tomato" })
      expect(mock_chat).to have_received(:with_temperature).with(0.2)
    end
  end

  describe "#model" do
    it "defaults to gemini-2.0-flash" do
      expect(described_class.new.model).to eq("gemini-2.0-flash")
    end

    it "reads from LLM_MODEL env var" do
      allow(ENV).to receive(:fetch).with("LLM_MODEL", "gemini-2.0-flash").and_return("gemini-2.5-pro")
      expect(described_class.new.model).to eq("gemini-2.5-pro")
    end
  end
end
