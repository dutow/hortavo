# Clear existing data
PlantFamily.destroy_all

# Solanaceae family
solanaceae = PlantFamily.create!(description: "Nightshade family. Important food crops including tomatoes, peppers, and eggplants.")
solanaceae.names.create!(language: :la, name: "Solanaceae")
solanaceae.names.create!(language: :en, name: "Nightshades")
solanaceae.names.create!(language: :pt, name: "Solanaceas")

tomato = solanaceae.plants.create!(
  description: "Warm-season fruit commonly grown in home gardens. Requires staking or caging for best results.",
  sun_requirement: :full_sun,
  water_requirement: :medium,
  soil_ph_min: 6.0,
  soil_ph_max: 6.8,
  frost_tolerant: false,
  min_temperature: 10,
  max_temperature: 35,
  spacing_cm: 60,
  row_spacing_cm: 90,
  sowing_depth_cm: 0.5,
  needs_light_to_germinate: false,
  indoor_start: true,
  direct_sow: false,
  germination_temp_min: 20,
  germination_temp_max: 30,
  indoor_sow_months: [2, 3, 4],
  transplant_months: [5, 6],
  harvest_months: [7, 8, 9, 10],
  days_to_germination_min: 5,
  days_to_germination_max: 10,
  days_to_transplant: 45,
  days_to_maturity: 75
)
tomato.names.create!(language: :en, name: "Tomato")
tomato.names.create!(language: :pt, name: "Tomate")
tomato.names.create!(language: :hu, name: "Paradicsom")
tomato.names.create!(language: :la, name: "Solanum lycopersicum")

san_marzano = tomato.varieties.create!(days_to_maturity: 80, description: "Classic Italian paste tomato. Elongated shape, meaty flesh, few seeds.")
san_marzano.names.create!(language: :en, name: "San Marzano")

cherry = tomato.varieties.create!(days_to_maturity: 65, spacing_cm: 45, description: "Small, sweet fruits. Prolific producer.")
cherry.names.create!(language: :en, name: "Cherry")

# Cucurbitaceae family
cucurbitaceae = PlantFamily.create!(description: "Gourd family. Includes cucumbers, melons, squash, and pumpkins.", rotation_notes: "3-4 year rotation recommended. Heavy feeders.")
cucurbitaceae.names.create!(language: :la, name: "Cucurbitaceae")
cucurbitaceae.names.create!(language: :en, name: "Cucurbits")
cucurbitaceae.names.create!(language: :pt, name: "Cucurbitaceas")

cucumber = cucurbitaceae.plants.create!(
  description: "Fast-growing warm-season vegetable. Can be grown vertically on trellises.",
  sun_requirement: :full_sun,
  water_requirement: :high,
  frost_tolerant: false,
  min_temperature: 15,
  max_temperature: 35,
  spacing_cm: 45,
  row_spacing_cm: 120,
  sowing_depth_cm: 2.0,
  direct_sow: true,
  indoor_start: true,
  germination_temp_min: 20,
  germination_temp_max: 30,
  outdoor_sow_months: [4, 5, 6],
  indoor_sow_months: [3, 4],
  transplant_months: [5, 6],
  harvest_months: [7, 8, 9],
  days_to_germination_min: 3,
  days_to_germination_max: 10,
  days_to_transplant: 30,
  days_to_maturity: 60
)
cucumber.names.create!(language: :en, name: "Cucumber")
cucumber.names.create!(language: :pt, name: "Pepino")
cucumber.names.create!(language: :hu, name: "Uborka")

black_beauty = cucumber.varieties.create!(days_to_maturity: 55, description: "Dark-skinned slicing cucumber with excellent flavor.")
black_beauty.names.create!(language: :en, name: "Black Beauty")

puts "Seeded: #{PlantFamily.count} families, #{Plant.count} plants, #{Variety.count} varieties"

# ── Plant Relationships ──────────────────────────

tomato = Plant.joins(:names).find_by(plant_names: { name: "Tomato" })
cucumber = Plant.joins(:names).find_by(plant_names: { name: "Cucumber" })

if tomato && cucumber
  # Companion plantings (some resolved, some placeholders)
  CompanionPlanting.find_or_create_by!(plant: tomato, companion_name: "Basil") do |cp|
    cp.relationship = :good
    cp.notes = "Improves flavor, repels pests"
  end

  CompanionPlanting.find_or_create_by!(plant: tomato, companion_name: "Carrot") do |cp|
    cp.relationship = :good
    cp.notes = "Carrots loosen soil for tomato roots"
  end

  CompanionPlanting.find_or_create_by!(plant: tomato, companion_name: "Fennel") do |cp|
    cp.relationship = :bad
    cp.notes = "Inhibits tomato growth"
  end

  CompanionPlanting.find_or_create_by!(plant: cucumber, companion_name: "Tomato") do |cp|
    cp.relationship = :good
    cp.companion_plant = tomato
  end

  # Succession plantings
  SuccessionPlanting.find_or_create_by!(plant: tomato, successor_name: "Lettuce") do |sp|
    sp.notes = "Quick crop after summer tomatoes"
  end

  SuccessionPlanting.find_or_create_by!(plant: tomato, successor_name: "Spinach") do |sp|
    sp.notes = "Cool season follow-up"
  end

  puts "Created plant relationships"
end

# ── Tags ──────────────────────────────────────────
Tag.destroy_all

tag_names = %w[
  vegetable fruit herb flower green-manure
  leafy root bulb legume
  perennial annual biennial climbing ground-cover
  nitrogen-fixer pollinator-friendly pest-repellent drought-tolerant fast-growing
  salad preserving microgreen
]

tag_names.each { |name| Tag.find_or_create_by!(name: name) }
puts "Seeded: #{Tag.count} tags"

# Assign tags to seed plants
tomato = Plant.joins(:names).find_by(plant_names: { name: "Tomato" })
cucumber = Plant.joins(:names).find_by(plant_names: { name: "Cucumber" })

if tomato
  %w[vegetable fruit annual].each do |tag_name|
    tag = Tag.find_by!(name: tag_name)
    PlantTag.find_or_create_by!(plant: tomato, tag: tag)
  end
  puts "Tagged Tomato"
end

if cucumber
  %w[vegetable fruit annual climbing].each do |tag_name|
    tag = Tag.find_by!(name: tag_name)
    PlantTag.find_or_create_by!(plant: cucumber, tag: tag)
  end
  puts "Tagged Cucumber"
end
