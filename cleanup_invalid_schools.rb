#!/usr/bin/env ruby

require_relative 'config/environment'

puts "🧹 Cleaning up invalid school entries..."
puts "=" * 50

# List of invalid school names that should be removed
invalid_names = [
  'Nachfrage',
  'Tag der offenen Tür', 
  'Belastungsstufen',
  'Schüler mit Migrationshintergrund',
  'Schulnummern',
  'Anmeldeverfahren'
]

puts "🔍 Checking for invalid schools in database..."

invalid_schools = School.where(name: invalid_names)
puts "Found #{invalid_schools.count} invalid schools:"
invalid_schools.each do |school|
  puts "  - #{school.name} (ID: #{school.id})"
end

if invalid_schools.any?
  puts "\n🗑️  Removing invalid schools..."
  invalid_schools.destroy_all
  puts "✅ Removed #{invalid_schools.count} invalid schools"
else
  puts "✅ No invalid schools found in database"
end

puts "\n📊 Current database state:"
puts "  Total schools: #{School.count}"
puts "  Gemeinschaftsschulen: #{School.joins(:school_type).where(school_types: {name: 'Gemeinschaftsschule'}).count}"

puts "\n🎉 Cleanup completed!"
