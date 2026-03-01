module Llm
  module Schemas
    class PlantIdentification < RubyLLM::Schema
      string :error, required: false, description: "Error message if the input is invalid, not a real plant/variety, or the variety doesn't belong to the stated plant. Null when identification is successful."
      object :family do
        string :en, description: "English family name (e.g. Cucurbitaceae)"
        string :pt, required: false, description: "Portuguese name"
        string :hu, required: false, description: "Hungarian name"
        string :la, required: false, description: "Latin/scientific name"
      end
      object :plant do
        string :en, description: "English common name"
        string :pt, required: false, description: "Portuguese name"
        string :hu, required: false, description: "Hungarian name"
        string :la, required: false, description: "Latin binomial"
      end
      object :variety do
        string :en, description: "Variety/cultivar name in English"
        string :pt, required: false, description: "Portuguese name"
        string :hu, required: false, description: "Hungarian name"
      end
      array :tags, of: :string, description: "Category tags (e.g. fruit, herb, root, legume, greens, vine)"
    end
  end
end
