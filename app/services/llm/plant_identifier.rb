module Llm
  class PlantIdentifier
    SYSTEM_PROMPT = <<~PROMPT
      You are a horticultural database assistant. Given a plant or variety name
      (in any language), identify:
      - The botanical family it belongs to
      - The plant species (common names in multiple languages)
      - The specific variety/cultivar
      - Relevant category tags

      VALIDATION RULES — you MUST reject invalid input:
      - If the input is not a real plant or variety, set the error field to
        explain why and set all name fields to null.
      - If the variety does not actually belong to the stated plant species
        (e.g. "Cucumber Black Beauty" when Black Beauty is a courgette/zucchini
        variety), set the error field to explain the correct plant species.
        Also set all name fields to null — do NOT silently correct the plant.
      - If the variety name is misspelled and you cannot confidently identify it,
        set the error field with a suggestion if possible.
      - Only return non-null identification when you are confident the
        plant-variety combination is real and correct.

      When identification is successful, leave the error field empty.

      For tags, prefer selecting from this existing list: %{existing_tags}
      You may suggest new tags only if the plant clearly belongs to a category
      not covered by the existing tags.

      Return names in as many languages as you know (English, Portuguese,
      Hungarian, Latin/scientific).
    PROMPT

    def initialize(client: Llm::Client.new)
      @client = client
    end

    def identify(user_input)
      existing_tags = Tag.pluck(:name).join(", ")
      system_prompt = format(SYSTEM_PROMPT, existing_tags: existing_tags)

      response = @client.ask_with_schema(
        system_prompt: system_prompt,
        user_prompt: "Identify: #{user_input}",
        schema: Schemas::PlantIdentification
      )

      error = response["error"]
      error = nil if error.blank? || error == "null"

      {
        error: error,
        family: response["family"],
        plant: response["plant"],
        variety: response["variety"],
        tags: response["tags"] || []
      }
    end
  end
end
