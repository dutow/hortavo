class VarietyCreator
  def initialize(identifier: Llm::PlantIdentifier.new, populator: Llm::PlantPopulator.new, validator: Llm::ResponseValidator.new)
    @identifier = identifier
    @populator = populator
    @validator = validator
  end

  def create(user_input)
    identification = @identifier.identify(user_input)

    if identification[:error].present?
      return { error: identification[:error] }
    end

    unless identification_valid?(identification)
      return { error: "LLM could not identify '#{user_input}' as a real plant or variety." }
    end

    existing_family = find_existing_family(identification[:family])
    existing_plant = find_existing_plant(identification[:plant])

    existing_family = existing_plant.plant_family if existing_plant

    population = @populator.populate(
      identification: identification,
      existing_plant: existing_plant
    )

    validate_population!(population)

    ActiveRecord::Base.transaction do
      family = existing_family || create_family(identification[:family], population[:family])
      plant = existing_plant || create_plant(family, identification, population[:plant])
      variety = create_variety(plant, population[:variety], identification[:variety])

      { family: family, plant: plant, variety: variety }
    end
  rescue Llm::Error => e
    { error: "LLM error: #{e.message}" }
  end

  private

  def identification_valid?(identification)
    plant_names = identification[:plant]
    plant_names.values.any? { |v| v.present? && v != "null" }
  end

  def find_existing_family(family_names)
    family_names.each do |_lang, name|
      next if name.blank?
      found = PlantFamilyName.where("LOWER(name) = LOWER(?)", name).first&.plant_family
      return found if found
    end
    nil
  end

  def find_existing_plant(plant_names)
    plant_names.each do |_lang, name|
      next if name.blank?
      found = PlantName.where("LOWER(name) = LOWER(?)", name).first&.plant
      return found if found
    end
    nil
  end

  def create_family(names, family_data)
    family = PlantFamily.create!(
      description: family_data&.dig("description"),
      rotation_notes: family_data&.dig("rotation_notes")
    )
    create_names(family, names, PlantFamilyName)
    family
  end

  def create_plant(family, identification, plant_data)
    attrs = extract_plant_attrs(plant_data)
    plant = family.plants.create!(attrs)

    create_names(plant, identification[:plant], PlantName)
    create_tags(plant, identification[:tags])
    create_companions(plant, plant_data["companions"]) if plant_data["companions"]
    create_successions(plant, plant_data["successions"]) if plant_data["successions"]

    plant
  end

  def create_variety(plant, variety_data, variety_names)
    attrs = diff_variety_attrs(variety_data, plant)
    attrs[:description] = variety_data["description"]
    variety = plant.varieties.create!(attrs)

    create_names(variety, variety_names, VarietyName)
    variety
  end

  def extract_plant_attrs(plant_data)
    attrs = {}
    Variety::OVERRIDABLE_FIELDS.each do |field|
      key = field.to_s
      attrs[field] = plant_data[key] if plant_data.key?(key)
    end
    attrs[:description] = plant_data["description"]
    attrs
  end

  def diff_variety_attrs(variety_data, plant)
    attrs = {}
    Variety::OVERRIDABLE_FIELDS.each do |field|
      key = field.to_s
      next unless variety_data.key?(key)
      variety_value = variety_data[key]
      plant_value = plant.send(field)

      if values_differ?(variety_value, plant_value)
        attrs[field] = variety_value
      end
    end
    attrs
  end

  def values_differ?(variety_value, plant_value)
    return false if variety_value.nil? && plant_value.nil?
    return true if variety_value.nil? || plant_value.nil?

    if variety_value.is_a?(Array) && plant_value.is_a?(Array)
      variety_value.sort != plant_value.sort
    else
      variety_value.to_s != plant_value.to_s
    end
  end

  def create_names(record, names_hash, name_class)
    is_first = true
    names_hash.each do |lang, name|
      next if name.blank?
      name_class.create!(
        name_class.reflect_on_all_associations(:belongs_to).first.name => record,
        language: lang.to_s,
        name: name,
        is_primary: is_first
      )
      is_first = false
    end
  end

  def create_tags(plant, tag_names)
    tag_names.each do |tag_name|
      tag = Tag.find_or_create_by!(name: tag_name.downcase.strip)
      plant.plant_tags.find_or_create_by!(tag: tag)
    end
  end

  def create_companions(plant, companions)
    companions.each do |companion|
      plant.companion_plantings.create!(
        companion_name: companion["name"],
        relationship: companion["relationship"],
        notes: companion["notes"]
      )
    end
  end

  def create_successions(plant, successions)
    successions.each do |succession|
      plant.succession_plantings.create!(
        successor_name: succession["name"],
        notes: succession["notes"]
      )
    end
  end

  def validate_population!(population)
    errors = []
    errors.concat(@validator.validate_plant_data(population[:plant])) if population[:plant]
    errors.concat(@validator.validate_plant_data(population[:variety])) if population[:variety]
    Rails.logger.warn("LLM response validation warnings: #{errors.join('; ')}") if errors.any?
  end
end
