class Plant < ApplicationRecord
  belongs_to :plant_family

  has_many :names, class_name: "PlantName", dependent: :destroy
  has_many :varieties, dependent: :destroy

  enum :sun_requirement, { full_sun: "full_sun", partial_shade: "partial_shade", full_shade: "full_shade" }, prefix: true
  enum :water_requirement, { low: "low", medium: "medium", high: "high" }, prefix: true

  def primary_name(language = :en)
    names.find_by(language: language, is_primary: true) ||
      names.find_by(is_primary: true) ||
      names.first
  end

  def display_name(language = :en)
    primary_name(language)&.name || "Unnamed"
  end
end
