class PlantFamily < ApplicationRecord
  has_many :names, class_name: "PlantFamilyName", dependent: :destroy
  has_many :plants, dependent: :destroy

  def primary_name(language = :en)
    names.find_by(language: language, is_primary: true) ||
      names.find_by(is_primary: true) ||
      names.first
  end

  def display_name(language = :en)
    primary_name(language)&.name || "Unnamed"
  end
end
