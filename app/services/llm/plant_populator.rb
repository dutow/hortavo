module Llm
  class PlantPopulator
    SYSTEM_PROMPT = <<~PROMPT
      You are a horticultural expert providing growing data for the
      Mediterranean climate of Anadia, Portugal (USDA Zone 10a, ~40°N latitude).

      IMPORTANT: All values must reflect this specific climate and location:
      - Calendar months adapted for Mediterranean growing seasons
      - Sun/water requirements as they apply in this hot, dry summer climate
      - Temperature tolerances relevant to mild winters / hot summers
      - Frost tolerance based on typical Anadia frost patterns

      Use metric units. Provide accurate, variety-specific data where it
      differs from the species norm.

      IMPORTANT: All referenced plant names (companions, successions) must be
      in singular form (e.g. "Pea" not "Peas", "Strawberry" not "Strawberries").
    PROMPT

    def initialize(client: Llm::Client.new)
      @client = client
    end

    def populate(identification:, existing_plant:)
      include_family = existing_plant.nil?
      include_plant = existing_plant.nil?

      schema = Schemas::PlantData.build(
        include_family: include_family,
        include_plant: include_plant
      )

      user_prompt = build_user_prompt(identification, existing_plant)

      response = @client.ask_with_schema(
        system_prompt: SYSTEM_PROMPT,
        user_prompt: user_prompt,
        schema: schema
      )

      {
        family: response["family"],
        plant: response["plant"],
        variety: response["variety"]
      }
    end

    private

    def build_user_prompt(identification, existing_plant)
      plant_name = identification[:plant]["en"] || identification[:plant].values.compact.first
      variety_name = identification[:variety]["en"] || identification[:variety].values.compact.first

      parts = ["Provide growing data for the variety '#{variety_name}' of '#{plant_name}'."]

      if existing_plant
        parts << ""
        parts << "The parent plant already exists in our database with these values:"
        parts << format_existing_plant(existing_plant)
        parts << ""
        parts << "Return the actual values for this specific variety for ALL fields."
      else
        parts << ""
        parts << "This is a new plant in our database. Provide complete data for both the plant species and this specific variety."
        parts << "Also include companion planting relationships and succession planting suggestions."
      end

      parts.join("\n")
    end

    def format_existing_plant(plant)
      lines = []
      Variety::OVERRIDABLE_FIELDS.each do |field|
        value = plant.send(field)
        next if value.nil?
        lines << "  #{field}: #{value}"
      end
      lines << "  description: #{plant.description}" if plant.description.present?
      lines.join("\n")
    end
  end
end
