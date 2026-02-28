class SuccessionPlantingsController < ApplicationController
  before_action :set_plant

  def create
    @succession_planting = @plant.succession_plantings.build(succession_planting_params)

    if params[:succession_planting][:successor_name].present?
      resolve_successor_plant
    end

    if @succession_planting.save
      redirect_to plant_path(@plant), notice: "Successor added."
    else
      redirect_to plant_path(@plant), alert: @succession_planting.errors.full_messages.join(", ")
    end
  end

  def destroy
    @succession_planting = @plant.succession_plantings.find(params[:id])
    @succession_planting.destroy!
    redirect_to plant_path(@plant), notice: "Successor removed."
  end

  private

  def set_plant
    @plant = Plant.find(params[:plant_id])
  end

  def succession_planting_params
    params.require(:succession_planting).permit(:successor_name, :notes)
  end

  def resolve_successor_plant
    name = @succession_planting.successor_name
    matching_plant = PlantName.where("LOWER(name) = LOWER(?)", name).first&.plant
    @succession_planting.successor_plant = matching_plant if matching_plant
  end
end
