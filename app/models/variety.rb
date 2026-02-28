class Variety < ApplicationRecord
  OVERRIDABLE_FIELDS = %i[
    sun_requirement water_requirement
    soil_ph_min soil_ph_max frost_tolerant
    min_temperature max_temperature
    spacing_cm row_spacing_cm
    sowing_depth_cm needs_light_to_germinate
    needs_soaking soaking_hours
    needs_scarification scarification_notes
    needs_stratification stratification_days
    direct_sow indoor_start
    germination_temp_min germination_temp_max
    indoor_sow_months outdoor_sow_months
    transplant_months harvest_months
    days_to_germination_min days_to_germination_max
    days_to_transplant days_to_maturity
  ].freeze

  belongs_to :plant
  has_one :plant_family, through: :plant

  has_many :names, class_name: "VarietyName", dependent: :destroy

  enum :sun_requirement, { full_sun: "full_sun", partial_shade: "partial_shade", full_shade: "full_shade" }, prefix: true
  enum :water_requirement, { low: "low", medium: "medium", high: "high" }, prefix: true

  OVERRIDABLE_FIELDS.each do |field|
    define_method(:"effective_#{field}") do
      send(field).nil? ? plant.send(field) : send(field)
    end
  end

  def overrides?(field)
    !send(field).nil?
  end

  def primary_name(language = :en)
    names.find_by(language: language, is_primary: true) ||
      names.find_by(is_primary: true) ||
      names.first
  end

  def display_name(language = :en)
    primary_name(language)&.name || "Unnamed"
  end
end
