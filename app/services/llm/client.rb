module Llm
  class Client
    attr_reader :model

    def initialize
      @model = ENV.fetch("LLM_MODEL", "gemini-2.0-flash")
    end

    def ask_with_schema(system_prompt:, user_prompt:, schema:)
      chat = RubyLLM.chat(model: @model)
      response = chat
        .with_instructions(system_prompt)
        .with_temperature(0.2)
        .with_schema(schema)
        .ask(user_prompt)

      response.content
    end
  end
end
