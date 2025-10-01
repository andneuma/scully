module OpenHouseDateExtractor
  # Extracts dates from websites along given keywords
  # 
  # This service orchestrates the complete flow:
  # 1. Scrape given website for DOM snippets containing keywords
  # 2. Pass snippets to AI service for prompt based date extraction (fixed return format)
  # 3. Return the extracted date or nil
  #
  # Usage:
  #   date = OpenHouseDateExtractor.extract_date('https://school.com')
  #   # Returns: "15.03.2025" or nil

  def self.valid_https_url?(url)
    uri = URI.parse(url)
    
    return false unless uri.scheme == 'https'
    return false unless uri.host && uri.host.include?('.')
    return false unless uri.host.split('.').length >= 2
    return false if uri.host.split('.').any?(&:empty?)
    
    true
  rescue URI::InvalidURIError
    false
  end

  def self.extract_date(website_url)
    return nil unless valid_https_url?(website_url)

    begin
      dom_snippets = WebsiteScraperService.scrape_and_extract_dom_snippets(website_url)
      
      return nil if dom_snippets.empty?

      extracted_date = AiService.extract_open_house_dates(dom_snippets)
      
      return nil if extracted_date == "NO_DATE" || extracted_date.blank?
      
      extracted_date
      
    rescue => e
      Rails.logger.error "OpenHouseDateExtractor error for #{website_url}: #{e.message}"
      nil
    end
  end

  # Test method for Rails console
  def self.test_extraction(website_url)
    puts "🔍 Testing Open House Date Extraction"
    puts "URL: #{website_url}"
    puts "=" * 60
    
    begin
      # Step 1: Get DOM snippets
      puts "Step 1: Extracting DOM snippets..."
      dom_snippets = WebsiteScraperService.scrape_and_extract_dom_snippets(website_url)
      
      if dom_snippets.empty?
        puts "❌ No open house keywords found"
        return { found: false, reason: "No keywords found" }
      end
      
      puts "✅ Found #{dom_snippets.count} DOM snippets"
      
      # Step 2: Extract date with AI
      puts "Step 2: Extracting date with AI..."
      extracted_date = AiService.extract_open_house_dates(dom_snippets)
      
      if extracted_date == "NO_DATE" || extracted_date.blank?
        puts "❌ AI could not extract a valid date"
        puts "AI response: #{extracted_date}"
        return { found: false, reason: "AI extraction failed", ai_response: extracted_date }
      end
      
      puts "✅ SUCCESS: Extracted date: #{extracted_date}"
      
      {
        found: true,
        date: extracted_date
        # snippets_count: dom_snippets.count,
        # dom_snippets: dom_snippets
      }
      
    rescue => e
      puts "❌ ERROR: #{e.message}"
      { found: false, error: e.message }
    end
  end
end
