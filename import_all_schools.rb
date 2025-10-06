#!/usr/bin/env ruby

# Script to import all schools from CSV
puts "Importing ALL schools from CSV (this will take a while)..."

# Clear existing data for fresh import
puts "Clearing existing data..."
Match.destroy_all
Subscription.destroy_all
School.destroy_all
User.destroy_all
SchoolType.destroy_all
Tag.destroy_all
SchoolTag.destroy_all

# Load all seed files
Dir[File.join(Rails.root, 'db', 'seeds', '*.rb')].sort.each do |file|
  puts "Loading #{File.basename(file)}..."
  load file
end

# Execute the seed functions in order
create_school_types
create_degrees  # Must come after school_types
create_schools  # Import 5 random schools using Capybara
create_users

puts "\nSeed data created successfully!"

# Import ALL schools using Capybara (not random mode)
puts "Importing ALL schools from CSV..."
importer = Importers::BerlinSchools::Importer.new(use_capybara: true)
importer.import

# Import demand statistics
puts "Scraping demand statistics for all schools..."
demand_scraper = Importers::DemandStatistics::Scraper.new
demand_scraper.scrape_all

puts "Import completed!"
