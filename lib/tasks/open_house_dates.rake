namespace :open_house do
  desc "Import open house dates - Phase 1: Structured data, Phase 2: AI extraction"
  task import: :environment do
    # Phase 1: Scrape structured data from district pages
    puts "PHASE 1: Scraping structured data from district pages"
    
    # Import Gymnasium dates
    puts "\n🏫 Processing Gymnasium open house dates..."
    gym_scraper = Importers::BerlinSchoolsLowEffort::Scrapers::OpenHouseScraper.new(
      base_url: 'https://www.gymnasium-berlin.net',
      school_type: 'Gymnasium'
    )
    gym_count = gym_scraper.scrape_and_update
    
    # Import Sekundarschulen dates
    puts "\n🏫 Processing Sekundarschulen open house dates..."
    sek_scraper = Importers::BerlinSchoolsLowEffort::Scrapers::OpenHouseScraper.new(
      base_url: 'https://www.sekundarschulen-berlin.de',
      school_type: ['Integrierte Sekundarschule (ISS)', 'Gemeinschaftsschule']
    )
    sek_count = sek_scraper.scrape_and_update
    
    puts "\n📊 Phase 1 complete: #{gym_count + sek_count} schools updated with structured data"
    
    # Phase 2: AI extraction for remaining schools using existing method
    puts "\nPHASE 2: AI extraction for schools without dates"
    
    schools_without_dates = School.where(open_school_date: nil)
                                  .where.not(school_website: nil)
    
    puts "Found #{schools_without_dates.count} schools without open house dates"
    
    if schools_without_dates.any?
      ai_success_count = 0
      schools_without_dates.each_with_index do |school, index|
        puts "[#{index + 1}/#{schools_without_dates.count}] Processing: #{school.name}..."
        
        # Use existing fetch_open_house_date method
        result = school.fetch_open_house_date
        
        if result.present?
          ai_success_count += 1
          puts "  ✓ Successfully extracted date: #{school.open_school_date}"
        else
          puts "  ⚠ No date found"
        end
      end
      
      puts "\n📊 Phase 2 complete: #{ai_success_count} schools updated via AI"
    else
      puts "No schools need AI extraction"
    end
    
    total_with_dates = School.where.not(open_school_date: nil).count
    puts "\n🎉 Total schools with open house dates: #{total_with_dates}"
  end
end
