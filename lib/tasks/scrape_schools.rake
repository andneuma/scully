namespace :schools do
  desc "Scrape open house dates for schools with no upcoming date [DEPRECATED - Use: bin/scrape_school_open_house_dates open_house]"
  task scrape_no_upcoming: :environment do
    puts "⚠️  DEPRECATED: This task is deprecated. Use 'bin/scrape_school_open_house_dates open_house' instead."
    puts "Starting scraping for schools with no upcoming date..."
    
    schools_to_scrape = School.no_upcoming_date
    
    if schools_to_scrape.empty?
      puts "No schools found with no upcoming date."
      return
    end
    
    puts "Found #{schools_to_scrape.count} schools to scrape:"
    schools_to_scrape.each do |school|
      puts "  - #{school.name} (#{school.website})"
    end
    
    puts "\nStarting scraping process..."
    
    schools_to_scrape.each_with_index do |school, index|
      puts "\n[#{index + 1}/#{schools_to_scrape.count}] Processing: #{school.name}"
      
      begin
        # Extract open house date from the school's website
        result = school.extract_open_house_date
        
        if result
          puts "  ✅ Successfully extracted date: #{school.reload.open_school_date}"
        else
          puts "  ⚠️  No date found or date not newer than existing"
        end
        
      rescue => e
        puts "  ❌ Error processing #{school.name}: #{e.message}"
        Rails.logger.error "Scraping error for #{school.name}: #{e.message}"
        Rails.logger.error e.backtrace.join("\n")
      end
      
      # Add a small delay to be respectful to the websites
      sleep(2)
    end
    
    puts "\nScraping completed!"
    
    # Show summary
    updated_schools = School.where.not(open_school_date: nil)
    puts "\nSummary:"
    puts "  Total schools: #{School.count}"
    puts "  Schools with open house dates: #{updated_schools.count}"
    puts "  Schools without dates: #{School.count - updated_schools.count}"
  end
  
  desc "Scrape all schools (regardless of current date status) [DEPRECATED - Use: bin/scrape_school_open_house_dates open_house --all]"
  task scrape_all: :environment do
    puts "⚠️  DEPRECATED: This task is deprecated. Use 'bin/scrape_school_open_house_dates open_house --all' instead."
    puts "Starting scraping for ALL schools..."
    
    schools = School.all
    
    if schools.empty?
      puts "No schools found."
      return
    end
    
    puts "Found #{schools.count} schools to scrape:"
    schools.each do |school|
      puts "  - #{school.name} (#{school.website})"
    end
    
    puts "\nStarting scraping process..."
    
    schools.each_with_index do |school, index|
      puts "\n[#{index + 1}/#{schools.count}] Processing: #{school.name}"
      
      begin
        # Extract open house date from the school's website
        result = school.extract_open_house_date
        
        if result
          puts "  ✅ Successfully extracted date: #{school.reload.open_school_date}"
        else
          puts "  ⚠️  No date found or date not newer than existing"
        end
        
      rescue => e
        puts "  ❌ Error processing #{school.name}: #{e.message}"
        Rails.logger.error "Scraping error for #{school.name}: #{e.message}"
        Rails.logger.error e.backtrace.join("\n")
      end
      
      # Add a small delay to be respectful to the websites
      sleep(2)
    end
    
    puts "\nScraping completed!"
    
    # Show summary
    updated_schools = School.where.not(open_school_date: nil)
    puts "\nSummary:"
    puts "  Total schools: #{School.count}"
    puts "  Schools with open house dates: #{updated_schools.count}"
    puts "  Schools without dates: #{School.count - updated_schools.count}"
  end
  
  desc "Show schools with no upcoming date"
  task list_no_upcoming: :environment do
    schools = School.no_upcoming_date
    
    if schools.empty?
      puts "No schools found with no upcoming date."
    else
      puts "Schools with no upcoming date (#{schools.count}):"
      schools.each do |school|
        puts "  - #{school.name}"
        puts "    Website: #{school.school_website}"
        puts "    Current date: #{school.open_school_date || 'None'}"
        puts "    Scraping URLs: #{school.school_websites_open_school&.join(', ') || 'None'}"
        puts
      end
    end
  end
end
