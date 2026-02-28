class PlantFamilyNamesController < ApplicationController
  before_action :set_family

  def create
    @name = @family.names.build(name_params)
    if @name.save
      redirect_to edit_plant_family_path(@family), notice: "Name added."
    else
      redirect_to edit_plant_family_path(@family), alert: "Could not add name: #{@name.errors.full_messages.join(', ')}"
    end
  end

  def destroy
    @name = @family.names.find(params[:id])
    @name.destroy
    redirect_to edit_plant_family_path(@family), notice: "Name removed."
  end

  def set_primary
    @name = @family.names.find(params[:id])
    @family.names.where(language: @name.language, is_primary: true).update_all(is_primary: false)
    @name.update!(is_primary: true)
    redirect_to edit_plant_family_path(@family), notice: "Primary name updated."
  end

  private

  def set_family
    @family = PlantFamily.find(params[:plant_family_id])
  end

  def name_params
    params.require(:plant_family_name).permit(:name, :language)
  end
end
