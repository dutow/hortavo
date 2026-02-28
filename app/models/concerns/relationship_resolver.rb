module RelationshipResolver
  extend ActiveSupport::Concern

  included do
    after_commit :resolve_plant_relationships, on: [:create, :update]
  end

  private

  def resolve_plant_relationships
    plant = self.plant
    return unless plant

    CompanionPlanting
      .where(companion_plant_id: nil)
      .where("LOWER(companion_name) = LOWER(?)", name)
      .update_all(companion_plant_id: plant.id)

    SuccessionPlanting
      .where(successor_plant_id: nil)
      .where("LOWER(successor_name) = LOWER(?)", name)
      .update_all(successor_plant_id: plant.id)
  end
end
