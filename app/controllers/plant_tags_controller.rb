class PlantTagsController < ApplicationController
  before_action :set_plant

  def create
    name = params.dig(:tag, :name).to_s.strip.downcase
    if name.blank?
      redirect_to plant_path(@plant), alert: "Tag name can't be blank."
      return
    end

    tag = Tag.find_or_create_by!(name: name)
    @plant_tag = @plant.plant_tags.build(tag: tag)

    if @plant_tag.save
      redirect_to plant_path(@plant), notice: "Tag added."
    else
      redirect_to plant_path(@plant), alert: "Tag already assigned."
    end
  end

  def destroy
    @plant_tag = @plant.plant_tags.find(params[:id])
    @plant_tag.destroy!
    redirect_to plant_path(@plant), notice: "Tag removed."
  end

  private

  def set_plant
    @plant = Plant.find(params[:plant_id])
  end
end
