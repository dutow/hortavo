class PlantsController < ApplicationController
  def index
    @selected_tags = params[:tag].to_s.split(",").map(&:strip).reject(&:blank?)
    @available_tags = Tag.joins(:plant_tags).distinct.order(:name)

    @families = if params[:q].present? || @selected_tags.any?
      filtered_families(params[:q], @selected_tags)
    else
      PlantFamily.includes(plants: [:names, varieties: :names], names: [])
        .joins(:plants)
        .distinct
        .order(:id)
    end
  end

  def show
    @plant = Plant.includes(
      :names, :plant_family, :tags,
      varieties: :names,
      companion_plantings: :companion_plant,
      succession_plantings: :successor_plant
    ).find(params[:id])
    @family = @plant.plant_family

    @reverse_companions = CompanionPlanting.includes(:plant)
      .where(companion_plant_id: @plant.id)

    @all_companions = @plant.companion_plantings + @reverse_companions
    @good_companions = @all_companions.select(&:relationship_good?)
    @bad_companions = @all_companions.select(&:relationship_bad?)
  end

  def new
    @plant = Plant.new
    @families_for_select = PlantFamily.includes(:names).order(:id)
  end

  def create
    ActiveRecord::Base.transaction do
      @family = if params[:plant][:family_name].present?
        family = PlantFamily.create!
        family.names.create!(
          language: params[:plant][:family_name_language].presence || :en,
          name: params[:plant][:family_name]
        )
        family
      else
        PlantFamily.find(params[:plant][:plant_family_id])
      end

      @plant = @family.plants.build(plant_params)
      if @plant.save
        if params[:plant][:name].present?
          @plant.names.create!(
            language: params[:plant][:name_language].presence || :en,
            name: params[:plant][:name]
          )
        end
        redirect_to plant_path(@plant), notice: "Plant created."
      else
        @families_for_select = PlantFamily.includes(:names).order(:id)
        render :new, status: :unprocessable_entity
      end
    end
  rescue ActiveRecord::RecordNotFound
    @families_for_select = PlantFamily.includes(:names).order(:id)
    @plant = Plant.new(plant_params)
    flash.now[:alert] = "Please select a valid family or provide a new family name."
    render :new, status: :unprocessable_entity
  end

  def edit
    @plant = Plant.includes(:names, :plant_family).find(params[:id])
    @families_for_select = PlantFamily.includes(:names).order(:id)
  end

  def update
    @plant = Plant.find(params[:id])
    if @plant.update(plant_params)
      redirect_to plant_path(@plant), notice: "Plant updated."
    else
      @families_for_select = PlantFamily.includes(:names).order(:id)
      render :edit, status: :unprocessable_entity
    end
  end

  def search
    @query = params[:q].to_s.strip
    return render(layout: false) if @query.blank?

    terms = @query.split.map { |t| "%#{t}%" }

    @matching_plants = Plant.includes(:names, :plant_family)
      .joins(:names)
      .where(terms.map { "plant_names.name ILIKE ?" }.join(" OR "), *terms)
      .distinct

    @matching_varieties = Variety.includes(:names, plant: [:names, :plant_family])
      .joins(:names)
      .where(terms.map { "variety_names.name ILIKE ?" }.join(" OR "), *terms)
      .distinct

    @matching_families = PlantFamily.includes(:names)
      .joins(:names)
      .where(terms.map { "plant_family_names.name ILIKE ?" }.join(" OR "), *terms)
      .distinct

    render layout: false
  end

  def autocomplete
    @query = params[:q].to_s.strip
    @plants = if @query.present?
      Plant.includes(:names)
        .joins(:names)
        .where("plant_names.name ILIKE ?", "%#{Plant.sanitize_sql_like(@query)}%")
        .distinct
        .limit(10)
    else
      Plant.none
    end

    render json: @plants.map { |p| { id: p.id, name: p.display_name } }
  end

  private

  def plant_params
    params.require(:plant).permit(
      :plant_family_id, :description, :sun_requirement, :water_requirement,
      :soil_ph_min, :soil_ph_max, :frost_tolerant, :min_temperature, :max_temperature,
      :spacing_cm, :row_spacing_cm, :sowing_depth_cm, :needs_light_to_germinate,
      :needs_soaking, :soaking_hours, :needs_scarification, :scarification_notes,
      :needs_stratification, :stratification_days, :direct_sow, :indoor_start,
      :germination_temp_min, :germination_temp_max,
      :days_to_germination_min, :days_to_germination_max,
      :days_to_transplant, :days_to_maturity,
      indoor_sow_months: [], outdoor_sow_months: [],
      transplant_months: [], harvest_months: []
    )
  end

  def filtered_families(query, tag_names)
    plant_scope = Plant.all

    if query.present?
      terms = query.split.map { |t| "%#{t}%" }

      plant_ids = PlantName.where(
        terms.map { "plant_names.name ILIKE ?" }.join(" OR "), *terms
      ).select(:plant_id)

      variety_plant_ids = VarietyName.joins(variety: :plant).where(
        terms.map { "variety_names.name ILIKE ?" }.join(" OR "), *terms
      ).select("plants.id")

      family_ids_by_name = PlantFamilyName.where(
        terms.map { "plant_family_names.name ILIKE ?" }.join(" OR "), *terms
      ).select(:plant_family_id)

      plant_scope = plant_scope.where(id: plant_ids)
        .or(Plant.where(id: variety_plant_ids))
        .or(Plant.where(plant_family_id: family_ids_by_name))
    end

    if tag_names.any?
      tag_names.each do |tag_name|
        tag_plant_ids = PlantTag.joins(:tag).where(tags: { name: tag_name }).select(:plant_id)
        plant_scope = plant_scope.where(id: tag_plant_ids)
      end
    end

    PlantFamily.includes(plants: [:names, varieties: :names], names: [])
      .joins(:plants)
      .where(plants: { id: plant_scope.select(:id) })
      .distinct
      .order(:id)
  end
end
