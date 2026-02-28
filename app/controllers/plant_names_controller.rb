class PlantNamesController < ApplicationController
  before_action :set_plant

  def create
    @name = @plant.names.build(name_params)
    if @name.save
      redirect_to edit_plant_path(@plant), notice: "Name added."
    else
      redirect_to edit_plant_path(@plant), alert: "Could not add name: #{@name.errors.full_messages.join(', ')}"
    end
  end

  def destroy
    @name = @plant.names.find(params[:id])
    @name.destroy
    redirect_to edit_plant_path(@plant), notice: "Name removed."
  end

  def set_primary
    @name = @plant.names.find(params[:id])
    @plant.names.where(language: @name.language, is_primary: true).update_all(is_primary: false)
    @name.update!(is_primary: true)
    redirect_to edit_plant_path(@plant), notice: "Primary name updated."
  end

  private

  def set_plant
    @plant = Plant.find(params[:plant_id])
  end

  def name_params
    params.require(:plant_name).permit(:name, :language)
  end
end
