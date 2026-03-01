
tag_names = %w[
  vegetable fruit herb flower green-manure
  leafy root bulb legume
  perennial annual biennial climbing ground-cover
  nitrogen-fixer pollinator-friendly pest-repellent drought-tolerant fast-growing
  salad preserving microgreen
]

tag_names.each { |name| Tag.find_or_create_by!(name: name) }
puts "Seeded: #{Tag.count} tags"
