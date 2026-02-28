class VarietyNamesController < ApplicationController
  before_action :set_plant
  before_action :set_variety

  def create
    @name = @variety.names.build(name_params)
    if @name.save
      redirect_to edit_plant_variety_path(@plant, @variety), notice: "Name added."
    else
      redirect_to edit_plant_variety_path(@plant, @variety), alert: "Could not add name: #{@name.errors.full_messages.join(', ')}"
    end
  end

  def destroy
    @name = @variety.names.find(params[:id])
    @name.destroy
    redirect_to edit_plant_variety_path(@plant, @variety), notice: "Name removed."
  end

  def set_primary
    @name = @variety.names.find(params[:id])
    @variety.names.where(language: @name.language, is_primary: true).update_all(is_primary: false)
    @name.update!(is_primary: true)
    redirect_to edit_plant_variety_path(@plant, @variety), notice: "Primary name updated."
  end

  private

  def set_plant
    @plant = Plant.find(params[:plant_id])
  end

  def set_variety
    @variety = @plant.varieties.find(params[:variety_id])
  end

  def name_params
    params.require(:variety_name).permit(:name, :language)
  end
end
