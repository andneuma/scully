# Service to scrape demand statistics from various school listing websites
# Extracts data about available spots vs. first choice applications
module Importers
  module DemandStatistics
    class Scraper
      require 'nokogiri'
      require 'open-uri'
  
  # Configuration for different sources
  SOURCES = [
    {
      name: 'Sekundarschulen Berlin',
      url: 'https://www.sekundarschulen-berlin.de/nachfrage',
      view_header_selector: '.view-header p',
      view_content_selector: '.view-content table tbody tr',
      school_name_selector: 'td.views-field-title a',
      available_spots_selector: 'td.views-field-field-pl-tze2025',
      first_choices_selector: 'td.views-field-field-erstw-nsche2025'
    },
    {
      name: 'Gymnasium Berlin',
      url: 'https://www.gymnasium-berlin.net/nachfrage',
      view_header_selector: '.view-header p',
      view_content_selector: '.view-content table tbody tr',
      school_name_selector: 'td.views-field-title a',
      available_spots_selector: 'td.views-field-field-pl-tze2025',
      first_choices_selector: 'td.views-field-field-erstw-nsche2025'
    }
    # Add more sources here as needed (e.g., Grundschulen Berlin)
  ].freeze
  
  attr_reader :stats, :errors
  
  def initialize(sources: SOURCES)
    @sources = sources
    @stats = {
      total_processed: 0,
      schools_matched: 0,
      schools_not_found: 0,
      records_created: 0,
      records_updated: 0,
      errors: 0
    }
    @errors = []
    @not_found_schools = []
  end
  
  # Main entry point - scrapes all configured sources
  def scrape_all
    puts "Starting demand statistics scraping..."
    puts "=" * 60
    
    @sources.each do |source|
      scrape_source(source)
    end
    
    print_summary
    
    @stats
  end
  
  private
  
  def scrape_source(source)
    puts "\n📊 Scraping: #{source[:name]}"
    puts "URL: #{source[:url]}"
    puts "-" * 60
    
    begin
      doc = fetch_page(source[:url])
      school_year = extract_school_year(doc, source[:view_header_selector])
      
      unless school_year
        @errors << "Could not extract school year from #{source[:name]}"
        @stats[:errors] += 1
        return
      end
      
      puts "School year: #{school_year}"
      
      rows = doc.css(source[:view_content_selector])
      puts "Found #{rows.count} schools in table"
      
      rows.each_with_index do |row, index|
        process_row(row, source, school_year, index + 1)
      end
      
    rescue StandardError => e
      @errors << "Error scraping #{source[:name]}: #{e.message}"
      @stats[:errors] += 1
      puts "❌ Error: #{e.message}"
    end
  end
  
  def fetch_page(url)
    html = URI.open(url, 'User-Agent' => 'Mozilla/5.0').read
    Nokogiri::HTML(html)
  end
  
  def extract_school_year(doc, selector)
    header_text = doc.at_css(selector)&.text
    return nil unless header_text
    
    # Extract year from text like "Nachfrage und angebotene Plätze für das Schuljahr 2025/26"
    # Convert to short format "25/26"
    match = header_text.match(/(\d{4})\/(\d{2})/)
    if match
      "#{match[1][2..3]}/#{match[2]}"
    else
      # Also try to match short format directly
      match = header_text.match(/(\d{2}\/\d{2})/)
      match ? match[1] : nil
    end
  end
  
  def process_row(row, source, school_year, row_number)
    @stats[:total_processed] += 1
    
    # Extract data from row
    school_name_element = row.at_css(source[:school_name_selector])
    return unless school_name_element
    
    school_name = school_name_element.text.strip
    available_spots = extract_number(row, source[:available_spots_selector])
    first_choices = extract_number(row, source[:first_choices_selector])
    
    # Try to find matching school
    school = find_school(school_name)
    
    unless school
      @stats[:schools_not_found] += 1
      @not_found_schools << school_name
      puts "  [#{row_number}] ⚠️  School not found: #{school_name}"
      return
    end
    
    # Create or update demand statistic
    demand_stat = DemandStatistic.find_or_initialize_by(
      school: school,
      school_year: school_year
    )
    
    is_new = demand_stat.new_record?
    
    demand_stat.assign_attributes(
      available_spots: available_spots,
      first_choices: first_choices,
      data_updated_at: Date.today
    )
    
    if demand_stat.save
      @stats[:schools_matched] += 1
      if is_new
        @stats[:records_created] += 1
        puts "  [#{row_number}] ✓ Created: #{school.name} (#{available_spots} spots, #{first_choices} choices)"
      else
        @stats[:records_updated] += 1
        puts "  [#{row_number}] ↻ Updated: #{school.name} (#{available_spots} spots, #{first_choices} choices)"
      end
    else
      @stats[:errors] += 1
      @errors << "Failed to save #{school_name}: #{demand_stat.errors.full_messages.join(', ')}"
      puts "  [#{row_number}] ❌ Error: #{demand_stat.errors.full_messages.join(', ')}"
    end
  end
  
  def extract_number(row, selector)
    text = row.at_css(selector)&.text&.strip
    return nil unless text
    
    # Remove any non-digit characters and convert to integer
    number = text.gsub(/\D/, '').to_i
    number.positive? ? number : nil
  end
  
  def find_school(scraped_name)
    # Try exact match first
    school = School.find_by('LOWER(name) = ?', scraped_name.downcase)
    return school if school
    
    # Try fuzzy matching - remove common suffixes and prefixes
    normalized_name = normalize_school_name(scraped_name)
    
    School.find_by('LOWER(name) LIKE ?', "%#{normalized_name}%") ||
      School.where('LOWER(name) LIKE ?', "#{normalized_name}%").first
  end
  
  def normalize_school_name(name)
    # Remove common school type suffixes for better matching
    name = name.downcase
    name = name.gsub(/\s*\(.*?\)\s*/, '') # Remove parentheses content
    name = name.gsub(/\s+(oberschule|gemeinschaftsschule|sekundarschule|grundschule|gymnasium|osz)$/, '')
    name.strip
  end
  
  def print_summary
    puts "\n" + "=" * 60
    puts "📈 SCRAPING SUMMARY"
    puts "=" * 60
    puts "Total schools processed: #{@stats[:total_processed]}"
    puts "Schools matched: #{@stats[:schools_matched]}"
    puts "  - New records created: #{@stats[:records_created]}"
    puts "  - Existing records updated: #{@stats[:records_updated]}"
    puts "Schools not found: #{@stats[:schools_not_found]}"
    puts "Errors: #{@stats[:errors]}"
    
    if @not_found_schools.any?
      puts "\n⚠️  Schools not found in database (#{@not_found_schools.count}):"
      @not_found_schools.first(10).each do |name|
        puts "  - #{name}"
      end
      if @not_found_schools.count > 10
        puts "  ... and #{@not_found_schools.count - 10} more"
      end
    end
    
    if @errors.any?
      puts "\n❌ Errors encountered:"
      @errors.each do |error|
        puts "  - #{error}"
      end
    end
    
    puts "=" * 60
  end
    end
  end
end
