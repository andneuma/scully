namespace :import do
  namespace :demand_statistics do
    desc 'Import demand statistics (Nachfrage) from school listing websites'
    task all: :environment do
      puts "🔍 Demand Statistics Importer"
      puts "=" * 60
      puts "This task imports demand data (available spots vs. first choices)"
      puts "from configured school listing websites."
      puts "=" * 60
      puts ""
      
      scraper = Importers::DemandStatistics::Scraper.new
      stats = scraper.scrape_all
      
      # Exit with error code if there were errors
      exit(1) if stats[:errors] > 0
    end
    
    desc 'Import demand statistics for a specific source'
    task :source, [:source_name] => :environment do |_t, args|
      source_name = args[:source_name] || 'Sekundarschulen Berlin'
      
      puts "🔍 Demand Statistics Importer - #{source_name}"
      puts "=" * 60
      
      source = Importers::DemandStatistics::Scraper::SOURCES.find { |s| s[:name] == source_name }
      
      unless source
        puts "❌ Source '#{source_name}' not found!"
        puts "Available sources:"
        Importers::DemandStatistics::Scraper::SOURCES.each do |s|
          puts "  - #{s[:name]}"
        end
        exit(1)
      end
      
      scraper = Importers::DemandStatistics::Scraper.new(sources: [source])
      stats = scraper.scrape_all
      
      exit(1) if stats[:errors] > 0
    end
  end
end

# Aliases for convenience
namespace :scrape do
  desc 'Scrape demand statistics (alias for import:demand_statistics:all)'
  task demand_statistics: 'import:demand_statistics:all'
end

desc 'Scrape demand statistics (alias for import:demand_statistics:all)'
task scrape_demand: 'import:demand_statistics:all'
