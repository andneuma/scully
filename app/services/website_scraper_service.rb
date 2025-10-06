module WebsiteScraperService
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
    "Kennenlernabend",
    "Kennenlerntag"
  ].freeze

  # Alias for backward compatibility with tests
  TARGET_PHRASES = OPEN_HOUSE_KEYWORDS

  def self.scrape_and_extract_dom_snippets(website_url)
    return [] unless website_url.present?

    begin
      # Step A: Fetch the DOM
      response = HTTParty.get(website_url, 
        timeout: 10,
        headers: {
          'User-Agent' => 'Mozilla/5.0 (compatible; SchoolOpenHouseTracker/1.0)'
        }
      )
      
      unless response.success?
        return []
      end

      # Parse the HTML content
      doc = Nokogiri::HTML(response.body)
      
      # Step B: Locate all parts where keywords appear
      relevant_elements = find_keyword_elements(doc)
      
      if relevant_elements.any?
        # Step C: Extract relevant DOM pieces with parent elements (up to 2nd level parent)
        dom_pieces = extract_relevant_dom_pieces(relevant_elements)
        return dom_pieces
      else
        return []
      end

    rescue HTTParty::Error, Timeout::Error, SocketError, Socket::ResolutionError => e
      Rails.logger.error "Error scraping #{website_url}: #{e.message}"
      []
    rescue => e
      Rails.logger.error "Unexpected error scraping #{website_url}: #{e.message}"
      []
    end
  end

  def self.scrape_all_schools
    School.find_each do |school|
      dom_snippets = scrape_and_extract_dom_snippets(school.school_website)
      
      if dom_snippets.any?
        Rails.logger.info "School #{school.name}: Found open house information"
        Rails.logger.info "Extracted #{dom_snippets.count} DOM snippets"
      end
      
      # Add a small delay to be respectful to websites
      sleep(1)
    end
  end

  # Test method for Rails console
  def self.test_parser(url)
    puts "🔍 Testing Website Scraper"
    puts "URL: #{url}"
    puts "=" * 60
    
    begin
      dom_snippets = scrape_and_extract_dom_snippets(url)
      
      if dom_snippets.any?
        extracted_date = AiService.extract_open_house_dates(dom_snippets)
        
        puts "✅ SUCCESS: Open house information found!"
        puts "Found #{dom_snippets.count} DOM snippets"
        puts "Extracted date: #{extracted_date}"
        
        puts "\n📝 Relevant DOM pieces:"
        dom_snippets.each_with_index do |piece, i|
          puts "  #{i+1}. #{piece[0..200]}..."
        end
        
        {
          found: true,
          date: extracted_date,
          snippets_found: dom_snippets.count,
          dom_snippets: dom_snippets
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
        # Stop if we hit the html or body element (too high up)
        break if current.name == 'html' || current.name == 'body'
        
        # Get the HTML content of this element
        html_content = current.to_html
        
        # Only include if it's substantial content (not just a single word)
        # and not too large (avoid entire page content)
        if html_content.length > 50 && html_content.length < 5000
          dom_pieces << html_content
          break # Found substantial content, stop going up
        end
        
        current = current.parent
        depth += 1
      end
    end
    
    dom_pieces.uniq
  end


end