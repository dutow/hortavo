class PlantFamiliesController < ApplicationController
  def show
    @family = PlantFamily.includes(:names, plants: :names).find(params[:id])
  end

  def edit
    @family = PlantFamily.includes(:names).find(params[:id])
  end

  def update
    @family = PlantFamily.find(params[:id])
    if @family.update(family_params)
      redirect_to plant_family_path(@family), notice: "Family updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def family_params
    params.require(:plant_family).permit(:description, :rotation_notes)
  end
end
