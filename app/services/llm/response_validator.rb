module Llm
  class ResponseValidator
    VALID_SUN = %w[full_sun partial_shade full_shade].freeze
    VALID_WATER = %w[low medium high].freeze
    MONTH_FIELDS = %w[indoor_sow_months outdoor_sow_months transplant_months harvest_months].freeze
    POSITIVE_INT_FIELDS = %w[spacing_cm row_spacing_cm soaking_hours stratification_days
                             days_to_germination_min days_to_germination_max
                             days_to_transplant days_to_maturity].freeze
    POSITIVE_DECIMAL_FIELDS = %w[sowing_depth_cm].freeze

    def validate_plant_data(data)
      errors = []

      errors.concat(validate_enum(data, "sun_requirement", VALID_SUN))
      errors.concat(validate_enum(data, "water_requirement", VALID_WATER))
      errors.concat(validate_range(data, "soil_ph_min", 0.0, 14.0))
      errors.concat(validate_range(data, "soil_ph_max", 0.0, 14.0))
      errors.concat(validate_range(data, "min_temperature", -50, 60))
      errors.concat(validate_range(data, "max_temperature", -50, 60))
      errors.concat(validate_range(data, "germination_temp_min", -10, 50))
      errors.concat(validate_range(data, "germination_temp_max", -10, 50))

      MONTH_FIELDS.each { |f| errors.concat(validate_months(data, f)) }
      POSITIVE_INT_FIELDS.each { |f| errors.concat(validate_positive(data, f)) }
      POSITIVE_DECIMAL_FIELDS.each { |f| errors.concat(validate_positive(data, f)) }

      errors
    end

    private

    def validate_enum(data, field, valid_values)
      return [] unless data.key?(field) && data[field].present?
      return [] if valid_values.include?(data[field])
      ["#{field}: invalid value '#{data[field]}', must be one of: #{valid_values.join(', ')}"]
    end

    def validate_range(data, field, min, max)
      return [] unless data.key?(field) && !data[field].nil?
      value = data[field].to_f
      return [] if value >= min && value <= max
      ["#{field}: value #{value} out of range #{min}..#{max}"]
    end

    def validate_months(data, field)
      return [] unless data.key?(field) && data[field].is_a?(Array)
      invalid = data[field].reject { |m| m.is_a?(Integer) && m >= 1 && m <= 12 }
      return [] if invalid.empty?
      ["#{field}: invalid month values #{invalid.inspect}, must be 1-12"]
    end

    def validate_positive(data, field)
      return [] unless data.key?(field) && !data[field].nil?
      return [] if data[field].to_f > 0
      ["#{field}: must be positive, got #{data[field]}"]
    end
  end
end
