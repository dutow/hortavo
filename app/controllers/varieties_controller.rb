class VarietiesController < ApplicationController
  before_action :set_plant
  before_action :set_variety, only: [:show, :edit, :update]

  def show
    @family = @plant.plant_family
  end

  def edit
  end

  def update
    if @variety.update(variety_params)
      redirect_to plant_variety_path(@plant, @variety), notice: "Variety updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def new
    @variety = @plant.varieties.build
  end

  def create
    @variety = @plant.varieties.build(variety_params)
    if @variety.save
      if params[:variety][:name].present?
        @variety.names.create!(
          language: params[:variety][:name_language].presence || :en,
          name: params[:variety][:name]
        )
      end
      redirect_to plant_variety_path(@plant, @variety), notice: "Variety created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def set_plant
    @plant = Plant.includes(:names, :plant_family).find(params[:plant_id])
  end

  def set_variety
    @variety = @plant.varieties.includes(:names).find(params[:id])
  end

  def variety_params
    params.require(:variety).permit(
      :description,
      :sun_requirement, :water_requirement,
      :soil_ph_min, :soil_ph_max, :frost_tolerant,
      :min_temperature, :max_temperature,
      :spacing_cm, :row_spacing_cm,
      :sowing_depth_cm, :needs_light_to_germinate,
      :needs_soaking, :soaking_hours,
      :needs_scarification, :scarification_notes,
      :needs_stratification, :stratification_days,
      :direct_sow, :indoor_start,
      :germination_temp_min, :germination_temp_max,
      :days_to_germination_min, :days_to_germination_max,
      :days_to_transplant, :days_to_maturity,
      indoor_sow_months: [], outdoor_sow_months: [],
      transplant_months: [], harvest_months: []
    )
  end
end
