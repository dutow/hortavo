#!/usr/bin/env ruby
require_relative "../config/environment"

if ARGV.empty?
  puts "Usage: ruby scripts/llm_add_variety.rb \"Plant Variety Name\""
  puts "Example: ruby scripts/llm_add_variety.rb \"Cucumber Black Beauty\""
  exit 1
end

input = ARGV.join(" ")
puts "Creating variety from: #{input}"
puts "Using model: #{ENV.fetch('LLM_MODEL', 'gemini-2.0-flash')}"
puts

creator = VarietyCreator.new
result = creator.create(input)

if result[:error]
  puts "ERROR: #{result[:error]}"
  exit 1
end

family = result[:family]
plant = result[:plant]
variety = result[:variety]

puts "=== Created Records ==="
puts
puts "Family: #{family.display_name} (id: #{family.id})"
family.names.each { |n| puts "  [#{n.language}] #{n.name}#{' (primary)' if n.is_primary}" }
puts "  Description: #{family.description}" if family.description.present?
puts "  Rotation notes: #{family.rotation_notes}" if family.rotation_notes.present?
puts

puts "Plant: #{plant.display_name} (id: #{plant.id})"
plant.names.each { |n| puts "  [#{n.language}] #{n.name}#{' (primary)' if n.is_primary}" }
puts "  Tags: #{plant.tags.pluck(:name).join(', ')}" if plant.tags.any?
puts "  Sun: #{plant.sun_requirement}, Water: #{plant.water_requirement}"
puts "  pH: #{plant.soil_ph_min}-#{plant.soil_ph_max}"
puts "  Temp: #{plant.min_temperature}-#{plant.max_temperature}°C"
puts "  Spacing: #{plant.spacing_cm}cm (rows: #{plant.row_spacing_cm}cm)"
puts "  Maturity: #{plant.days_to_maturity} days"
puts "  Indoor sow months: #{plant.indoor_sow_months&.join(', ')}"
puts "  Outdoor sow months: #{plant.outdoor_sow_months&.join(', ')}"
puts "  Transplant months: #{plant.transplant_months&.join(', ')}"
puts "  Harvest months: #{plant.harvest_months&.join(', ')}"
if plant.companion_plantings.any?
  puts "  Companions:"
  plant.companion_plantings.each { |c| puts "    #{c.relationship}: #{c.companion_name}" }
end
if plant.succession_plantings.any?
  puts "  Successions:"
  plant.succession_plantings.each { |s| puts "    #{s.successor_name}" }
end
puts

puts "Variety: #{variety.display_name} (id: #{variety.id})"
variety.names.each { |n| puts "  [#{n.language}] #{n.name}#{' (primary)' if n.is_primary}" }
puts "  Description: #{variety.description}" if variety.description.present?
puts "  Overrides:"
Variety::OVERRIDABLE_FIELDS.each do |field|
  if variety.overrides?(field)
    puts "    #{field}: #{variety.send(field)} (plant: #{plant.send(field)})"
  end
end
puts
puts "Done! View at: /plants/#{plant.id}/varieties/#{variety.id}"
