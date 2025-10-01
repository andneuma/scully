class WebsiteScraperService
  TARGET_PHRASES = [
    "Tag der offenen Tür",
    "Tage der offenen Tür", 
    "Tag der offenen Türe",
    "Tage der offenen Türe",
    "Offene Tür",
    "Offene Türe",
    "Informationstag",
    "Informationsabend",
    "Schnuppertag",
    "Kennenlernabend"
  ].freeze

  def initialize(school)
    @school = school
  end

  def scrape_and_check
    return unless @school.website.present?

    begin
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
      
      # Remove script and style elements
      doc.css('script, style').remove
      
      # Get all text content
      text_content = doc.text.gsub(/\s+/, ' ').strip
      
      # Check for target phrases
      found_phrases = []
      TARGET_PHRASES.each do |phrase|
        if text_content.match?(/#{Regexp.escape(phrase)}/i)
          found_phrases << phrase
        end
      end

      # Create matches for new findings
      found_phrases.each do |phrase|
        # Check if we already have this match recently (within last 30 days)
        existing_match = @school.matches.where(
          phrase: phrase,
          found_at: 30.days.ago..Time.current
        ).first

        unless existing_match
          match = @school.matches.create!(
            phrase: phrase,
            found_at: Time.current,
            url: @school.website,
            notified: false
          )
          
          Rails.logger.info "Found new match: #{phrase} for school #{@school.name}"
        end
      end

      # Update last checked timestamp
      @school.update!(last_checked: Time.current)
      
      found_phrases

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
        Rails.logger.info "School #{school.name}: Found #{found_phrases.count} phrases: #{found_phrases.join(', ')}"
      end
      
      # Add a small delay to be respectful to websites
      sleep(1)
    end
  end
end
