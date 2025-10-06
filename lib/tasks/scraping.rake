namespace :scraping do
  desc "Scrape all school websites for open house announcements [DEPRECATED - Use: bin/scrape_school_open_house_dates open_house --all]"
  task check_schools: :environment do
    puts "⚠️  DEPRECATED: This task is deprecated. Use 'bin/scrape_school_open_house_dates open_house --all' instead."
    puts "Starting to scrape school websites..."
    start_time = Time.current
    
    WebsiteScraperService.scrape_all_schools
    
    end_time = Time.current
    duration = (end_time - start_time).round(2)
    
    puts "Finished scraping #{School.count} schools in #{duration} seconds"
    
    # Show summary of recent matches
    recent_matches = Match.where('found_at > ?', 1.day.ago).includes(:school)
    if recent_matches.any?
      puts "\nRecent matches found:"
      recent_matches.each do |match|
        puts "- #{match.school.name}: '#{match.phrase}' (#{match.found_at.strftime('%Y-%m-%d %H:%M')})"
      end
    else
      puts "\nNo new matches found in the last 24 hours."
    end
  end

  desc "Test scraping for a specific school [DEPRECATED - Use: bin/scrape_school_open_house_dates test --school-id ID]"
  task :test_school, [:school_id] => :environment do |t, args|
    puts "⚠️  DEPRECATED: This task is deprecated. Use 'bin/scrape_school_open_house_dates test --school-id #{args[:school_id]}' instead."
    school_id = args[:school_id]
    
    if school_id.blank?
      puts "Usage: rails scraping:test_school[SCHOOL_ID]"
      exit 1
    end
    
    school = School.find_by(id: school_id)
    unless school
      puts "School with ID #{school_id} not found"
      exit 1
    end
    
    puts "Testing scraping for: #{school.name}"
    puts "Website: #{school.website}"
    puts "---"
    
    scraper = WebsiteScraperService.new(school)
    found_phrases = scraper.scrape_and_check
    
    if found_phrases.any?
      puts "✓ Found #{found_phrases.count} matching phrases:"
      found_phrases.each { |phrase| puts "  - #{phrase}" }
    else
      puts "✗ No matching phrases found"
    end
    
    puts "Open school date: #{school.open_school_date || 'Not specified'}"
  end
end
