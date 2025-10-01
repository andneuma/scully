class WebsiteScraperService
  require 'nokogiri'
  require 'date'
  require 'net/http'
  require 'json'

  # German open house keywords for DOM search
  OPEN_HOUSE_KEYWORDS = [
    "Tag der offenen Tür",
    "Tage der offenen Tür", 
    "Tag der offenen Türe",
    "Tage der offenen Türe",
    "Offene Tür",
    "Offene Türe",
    "Schulbesichtigung",
    "Informationsveranstaltung",
    "Elterninfo",
    "Schulinfo",
    "Besichtigung",
    "Schulführung",
    "Informationstag",
    "Informationsabend",
    "Schnuppertag",
    "Kennenlernabend"
  ].freeze

  # Alias for backward compatibility with tests
  TARGET_PHRASES = OPEN_HOUSE_KEYWORDS

  # AI service is now handled by separate AiService class

  def initialize(school)
    @school = school
  end

  def scrape_and_check
    return unless @school.website.present?

    begin
      # Step A: Fetch the DOM
      response = HTTParty.get(@school.website, 
        timeout: 10,
        headers: {
          'User-Agent' => 'Mozilla/5.0 (compatible; SchoolOpenHouseTracker/1.0)'
        }
      )
      
      unless response.success?
        @school.update!(last_checked: Time.current)
        return []
      end

      # Parse the HTML content
      doc = Nokogiri::HTML(response.body)
      
      # Step B: Locate all parts where keywords appear
      relevant_elements = self.class.find_keyword_elements(doc)
      
      if relevant_elements.any?
        # Step C: Extract relevant DOM pieces with parent elements
        dom_pieces = self.class.extract_relevant_dom_pieces(relevant_elements)
        
        # Step D: Pass to AI for date extraction
        extracted_date = AiService.extract_open_house_dates(dom_pieces)
        
        if extracted_date && extracted_date != "NO_DATE"
          # Step E: Create match with extracted date
          create_match_with_date(extracted_date, relevant_elements.first)
        else
          # Create basic matches for found phrases even without AI date extraction
          create_basic_matches(relevant_elements)
        end
      end

      # Update last checked timestamp
      @school.update!(last_checked: Time.current)
      
      # Return found phrases for testing
      if relevant_elements.any?
        found_phrases = []
        relevant_elements.each do |element|
          matched_keyword = OPEN_HOUSE_KEYWORDS.find do |keyword|
            element.text.match?(/#{Regexp.escape(keyword)}/i)
          end
          found_phrases << matched_keyword if matched_keyword
        end
        return found_phrases.uniq
      else
        return []
      end

    rescue HTTParty::Error, Timeout::Error, SocketError, Socket::ResolutionError => e
      Rails.logger.error "Error scraping #{@school.website}: #{e.message}"
      @school.update!(last_checked: Time.current)
      []
    rescue => e
      Rails.logger.error "Unexpected error scraping #{@school.website}: #{e.message}"
      @school.update!(last_checked: Time.current)
      []
    end
  end

  def self.scrape_all_schools
    School.find_each do |school|
      scraper = new(school)
      found_phrases = scraper.scrape_and_check
      
      if found_phrases.any?
        Rails.logger.info "School #{school.name}: Found open house information"
      end
      
      # Add a small delay to be respectful to websites
      sleep(1)
    end
  end

  # Test method for Rails console
  def self.test_parser(url)
    puts "🔍 Testing AI-Powered Website Scraper"
    puts "URL: #{url}"
    puts "=" * 60
    
    begin
      response = HTTParty.get(url, 
        timeout: 10,
        headers: {
          'User-Agent' => 'Mozilla/5.0 (compatible; SchoolOpenHouseTracker/1.0)'
        }
      )
      
      unless response.success?
        puts "❌ FAILED: HTTP #{response.code}"
        return { found: false, error: "HTTP #{response.code}" }
      end

      doc = Nokogiri::HTML(response.body)
      relevant_elements = find_keyword_elements(doc)
      
      if relevant_elements.any?
        dom_pieces = extract_relevant_dom_pieces(relevant_elements)
        extracted_date = AiService.extract_open_house_dates(dom_pieces)
        
        puts "✅ SUCCESS: Open house information found!"
        puts "Found #{relevant_elements.count} relevant elements"
        puts "Extracted date: #{extracted_date}"
        
        puts "\n📝 Relevant DOM pieces:"
        dom_pieces.each_with_index do |piece, i|
          puts "  #{i+1}. #{piece[0..200]}..."
        end
        
        {
          found: true,
          date: extracted_date,
          elements_found: relevant_elements.count,
          dom_pieces: dom_pieces
        }
      else
        puts "❌ FAILED: No open house keywords found"
        puts "Searched for: #{OPEN_HOUSE_KEYWORDS.join(', ')}"
        { found: false }
      end
      
    rescue => e
      puts "❌ ERROR: #{e.message}"
      { found: false, error: e.message }
    end
  end

  private

  # Step B: Find all elements containing open house keywords
  def self.find_keyword_elements(doc)
    elements = []
    
    OPEN_HOUSE_KEYWORDS.each do |keyword|
      # Search for elements containing the keyword (case insensitive)
      doc.css('*').each do |element|
        if element.text.match?(/#{Regexp.escape(keyword)}/i)
          elements << element
        end
      end
    end
    
    elements.uniq
  end

  # Step C: Extract relevant DOM pieces with parent elements
  def self.extract_relevant_dom_pieces(elements)
    dom_pieces = []
    
    elements.each do |element|
      # Include the element itself and up to 2 parent elements
      current = element
      depth = 0
      
      while current && depth < 3
        # Get the HTML content of this element
        html_content = current.to_html
        
        # Only include if it's substantial content (not just a single word)
        if html_content.length > 50
          dom_pieces << html_content
          break # Found substantial content, stop going up
        end
        
        current = current.parent
        depth += 1
      end
    end
    
    dom_pieces.uniq
  end


  # Step E: Create match with extracted date
  def create_match_with_date(extracted_date, element)
    # Check if we already have this match recently (within last 30 days)
    existing_match = @school.matches.where(
      phrase: "Open House Event",
      found_at: 30.days.ago..Time.current
    ).first

    unless existing_match
      @school.matches.create!(
        phrase: "Open House Event",
        found_at: Time.current,
        url: @school.website,
        notified: false,
        extracted_date: extracted_date
      )
      
      Rails.logger.info "Found new AI-extracted match: #{extracted_date} for school #{@school.name}"
    end
  end

  # Create basic matches for found phrases
  def create_basic_matches(elements)
    elements.each do |element|
      # Find which keyword was matched
      matched_keyword = OPEN_HOUSE_KEYWORDS.find do |keyword|
        element.text.match?(/#{Regexp.escape(keyword)}/i)
      end
      
      next unless matched_keyword
      
      # Check if we already have this match recently (within last 30 days)
      existing_match = @school.matches.where(
        phrase: matched_keyword,
        found_at: 30.days.ago..Time.current
      ).first

      unless existing_match
        @school.matches.create!(
          phrase: matched_keyword,
          found_at: Time.current,
          url: @school.website,
          notified: false
        )
        
        Rails.logger.info "Found new keyword match: #{matched_keyword} for school #{@school.name}"
      end
    end
  end
end