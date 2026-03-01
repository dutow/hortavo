module Llm
  module Schemas
    class PlantData
      GROWING_FIELDS = {
        sun_requirement: { type: :string, enum: %w[full_sun partial_shade full_shade], description: "Sun requirement" },
        water_requirement: { type: :string, enum: %w[low medium high], description: "Water requirement" },
        soil_ph_min: { type: :number, description: "Minimum soil pH (0-14)" },
        soil_ph_max: { type: :number, description: "Maximum soil pH (0-14)" },
        frost_tolerant: { type: :boolean, description: "Can tolerate frost?" },
        min_temperature: { type: :integer, description: "Minimum temperature in °C" },
        max_temperature: { type: :integer, description: "Maximum temperature in °C" },
        spacing_cm: { type: :integer, description: "Plant spacing in cm" },
        row_spacing_cm: { type: :integer, description: "Row spacing in cm" },
        sowing_depth_cm: { type: :number, description: "Sowing depth in cm" },
        needs_light_to_germinate: { type: :boolean, description: "Needs light to germinate?" },
        needs_soaking: { type: :boolean, description: "Seeds need soaking?" },
        soaking_hours: { type: :integer, description: "Hours to soak seeds (null if not needed)" },
        needs_scarification: { type: :boolean, description: "Seeds need scarification?" },
        scarification_notes: { type: :string, description: "Scarification instructions (null if not needed)" },
        needs_stratification: { type: :boolean, description: "Seeds need stratification?" },
        stratification_days: { type: :integer, description: "Days of stratification (null if not needed)" },
        direct_sow: { type: :boolean, description: "Can be direct sown outdoors?" },
        indoor_start: { type: :boolean, description: "Can be started indoors?" },
        germination_temp_min: { type: :integer, description: "Minimum germination temperature in °C" },
        germination_temp_max: { type: :integer, description: "Maximum germination temperature in °C" },
        indoor_sow_months: { type: :array, items: :integer, description: "Months for indoor sowing (1-12)" },
        outdoor_sow_months: { type: :array, items: :integer, description: "Months for outdoor sowing (1-12)" },
        transplant_months: { type: :array, items: :integer, description: "Months for transplanting (1-12)" },
        harvest_months: { type: :array, items: :integer, description: "Months for harvesting (1-12)" },
        days_to_germination_min: { type: :integer, description: "Minimum days to germination" },
        days_to_germination_max: { type: :integer, description: "Maximum days to germination" },
        days_to_transplant: { type: :integer, description: "Days from sowing to transplant" },
        days_to_maturity: { type: :integer, description: "Days to maturity from transplant or direct sow" }
      }.freeze

      def self.build(include_family:, include_plant:)
        schema = { type: "object", properties: {}, required: [] }

        if include_family
          schema[:properties][:family] = {
            type: "object",
            properties: {
              description: { type: "string", description: "Brief family description" },
              rotation_notes: { type: "string", description: "Crop rotation guidance" }
            },
            required: %w[description rotation_notes]
          }
          schema[:required] << "family"
        end

        if include_plant
          plant_props = { description: { type: "string", description: "Plant species description" } }
          plant_required = %w[description]

          GROWING_FIELDS.each do |name, config|
            plant_props[name] = build_field(config)
            plant_required << name.to_s
          end

          plant_props[:companions] = {
            type: "array",
            items: {
              type: "object",
              properties: {
                name: { type: "string", description: "Companion plant common name in English, singular form (e.g. 'Pea' not 'Peas')" },
                relationship: { type: "string", enum: %w[good bad] },
                notes: { type: "string", description: "Why this companion relationship exists" }
              },
              required: %w[name relationship]
            },
            description: "Companion planting relationships"
          }

          plant_props[:successions] = {
            type: "array",
            items: {
              type: "object",
              properties: {
                name: { type: "string", description: "Successor plant common name in English, singular form (e.g. 'Strawberry' not 'Strawberries')" },
                notes: { type: "string", description: "Why this succession works" }
              },
              required: %w[name]
            },
            description: "Succession planting suggestions"
          }

          schema[:properties][:plant] = { type: "object", properties: plant_props, required: plant_required }
          schema[:required] << "plant"
        end

        variety_props = { description: { type: "string", description: "Variety-specific description" } }
        variety_required = %w[description]

        GROWING_FIELDS.each do |name, config|
          variety_props[name] = build_field(config)
          variety_required << name.to_s
        end

        schema[:properties][:variety] = { type: "object", properties: variety_props, required: variety_required }
        schema[:required] << "variety"

        schema[:additionalProperties] = false
        schema
      end

      def self.build_field(config)
        field = { type: config[:type].to_s, description: config[:description] }
        field[:enum] = config[:enum] if config[:enum]
        if config[:type] == :array
          field[:items] = { type: config[:items].to_s }
        end
        field
      end
    end
  end
end
