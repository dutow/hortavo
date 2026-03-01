require "rails_helper"

RSpec.describe Llm::ResponseValidator do
  describe "#validate_plant_data" do
    it "passes valid data" do
      data = {
        "sun_requirement" => "full_sun",
        "water_requirement" => "high",
        "soil_ph_min" => 6.0,
        "soil_ph_max" => 7.0,
        "min_temperature" => 15,
        "max_temperature" => 35,
        "spacing_cm" => 45,
        "indoor_sow_months" => [2, 3],
        "harvest_months" => [6, 7, 8]
      }

      errors = described_class.new.validate_plant_data(data)
      expect(errors).to be_empty
    end

    it "rejects invalid pH range" do
      data = { "soil_ph_min" => -1.0, "soil_ph_max" => 15.0 }
      errors = described_class.new.validate_plant_data(data)
      expect(errors).to include(a_string_matching(/soil_ph_min/))
      expect(errors).to include(a_string_matching(/soil_ph_max/))
    end

    it "rejects invalid temperature range" do
      data = { "min_temperature" => -60, "max_temperature" => 70 }
      errors = described_class.new.validate_plant_data(data)
      expect(errors).to include(a_string_matching(/min_temperature/))
      expect(errors).to include(a_string_matching(/max_temperature/))
    end

    it "rejects invalid months" do
      data = { "indoor_sow_months" => [0, 13] }
      errors = described_class.new.validate_plant_data(data)
      expect(errors).to include(a_string_matching(/indoor_sow_months/))
    end

    it "rejects invalid enum values" do
      data = { "sun_requirement" => "partly_cloudy" }
      errors = described_class.new.validate_plant_data(data)
      expect(errors).to include(a_string_matching(/sun_requirement/))
    end

    it "rejects negative spacing" do
      data = { "spacing_cm" => -10 }
      errors = described_class.new.validate_plant_data(data)
      expect(errors).to include(a_string_matching(/spacing_cm/))
    end

    it "cleans invalid values and returns errors" do
      data = { "soil_ph_min" => -1.0, "sun_requirement" => "full_sun", "spacing_cm" => 45 }
      errors = described_class.new.validate_plant_data(data)
      expect(errors.length).to eq(1)
    end
  end
end
