class CompanionPlanting < ApplicationRecord
  belongs_to :plant
  belongs_to :companion_plant, class_name: "Plant", optional: true

  enum :relationship, { good: "good", bad: "bad" }, prefix: true

  validates :companion_name, presence: true
  validates :companion_name, uniqueness: { scope: :plant_id }
  validates :relationship, presence: true

  def resolved?
    companion_plant_id.present?
  end
end
