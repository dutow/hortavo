class SuccessionPlanting < ApplicationRecord
  belongs_to :plant
  belongs_to :successor_plant, class_name: "Plant", optional: true

  validates :successor_name, presence: true
  validates :successor_name, uniqueness: { scope: :plant_id }

  def resolved?
    successor_plant_id.present?
  end
end
