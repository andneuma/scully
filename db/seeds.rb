# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Clear existing data for fresh seeding
puts "Clearing existing data..."
Match.destroy_all
Subscription.destroy_all
School.destroy_all
User.destroy_all
SchoolType.destroy_all
Tag.destroy_all
SchoolTag.destroy_all

puts "Creating fresh seed data..."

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
puts "Sample login: test@example.com / password123"
puts "Default login: user@test.com / secret123"

# Import schools using existing importer
# Check environment variables for import options
count = ENV['IMPORT_COUNT']&.to_i
quick_mode = ENV['QUICK_MODE'] == 'true'
update_stats = ENV['UPDATE_STATS'] == 'true'

# Use existing importer directly
importer = Importers::BerlinSchools::Importer.new(
  random_mode: count ? true : false,  # Use random mode only if count is specified
  random_count: count || 10,          # Use count or default to 10
  use_capybara: !quick_mode,          # Use Capybara unless quick mode
  test_mode: quick_mode,              # Quick mode flag (fast HTTP)
  skip_existing: !update_stats,       # Skip existing schools unless update_stats is true
  update_stats: update_stats && !quick_mode  # Update stats only if not in quick mode
)

importer.import

# Import demand statistics
demand_scraper = Importers::DemandStatistics::Scraper.new
demand_scraper.scrape_all