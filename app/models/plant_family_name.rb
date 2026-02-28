class PlantFamilyName < ApplicationRecord
  include Nameable

  belongs_to :plant_family

  validates :language, presence: true
  validates :name, presence: true
  validates :name, uniqueness: { scope: [:plant_family_id, :language] }
end
