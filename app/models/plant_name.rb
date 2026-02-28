class PlantName < ApplicationRecord
  include Nameable
  include RelationshipResolver

  belongs_to :plant

  validates :language, presence: true
  validates :name, presence: true
  validates :name, uniqueness: { scope: [:plant_id, :language] }
end
