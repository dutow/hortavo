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
