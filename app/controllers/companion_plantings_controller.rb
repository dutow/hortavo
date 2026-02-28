class CompanionPlantingsController < ApplicationController
  before_action :set_plant

  def create
    @companion_planting = @plant.companion_plantings.build(companion_planting_params)

    if params[:companion_planting][:companion_name].present?
      resolve_companion_plant
    end

    if @companion_planting.save
      redirect_to plant_path(@plant), notice: "Companion added."
    else
      redirect_to plant_path(@plant), alert: @companion_planting.errors.full_messages.join(", ")
    end
  end

  def destroy
    @companion_planting = @plant.companion_plantings.find(params[:id])
    @companion_planting.destroy!
    redirect_to plant_path(@plant), notice: "Companion removed."
  end

  private

  def set_plant
    @plant = Plant.find(params[:plant_id])
  end

  def companion_planting_params
    params.require(:companion_planting).permit(:companion_name, :relationship, :notes)
  end

  def resolve_companion_plant
    name = @companion_planting.companion_name
    matching_plant = PlantName.where("LOWER(name) = LOWER(?)", name).first&.plant
    @companion_planting.companion_plant = matching_plant if matching_plant
  end
end
