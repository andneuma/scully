module GeocoderService
  include HTTParty
  
  base_uri 'https://nominatim.openstreetmap.org'
  
  def self.geocode(address)
    return nil if address.blank?
    
    # Clean and format the address for better geocoding
    cleaned_address = clean_address_for_geocoding(address)
    
    # Try multiple geocoding strategies
    result = try_geocoding_strategies(cleaned_address, address)
    
    result
  end
  
  def self.clean_address_for_geocoding(address)
    # Fix common formatting issues
    cleaned = address.dup
    
    # Fix missing spaces between street and postal code - more specific patterns
    cleaned = cleaned.gsub(/(\d{5})([A-Z])/, '\1 \2')  # "13189Berlin" -> "13189 Berlin"
    cleaned = cleaned.gsub(/(\d{5})(\d{5})/, '\1 \2')  # "1318912345" -> "13189 12345"
    
    # Fix missing spaces between house number and postal code
    # Pattern: digit(s) followed by 5 digits (postal code) - be more specific
    cleaned = cleaned.gsub(/(\d+)(\d{5})/, '\1 \2')  # "4712053" -> "47 12053"
    
    # Ensure proper spacing
    cleaned = cleaned.gsub(/\s+/, ' ').strip
    
    # Add Berlin if not present
    cleaned += ', Berlin, Deutschland' unless cleaned.match?(/Berlin|Deutschland/i)
    
    cleaned
  end
  
  def self.try_geocoding_strategies(cleaned_address, original_address)
    # Extract postal code for matching
    postal_code = extract_postal_code(original_address)
    
    strategies = [
      # Strategy 1: Use structured format: "School Name, Street + Number, Postal Code"
      -> { geocode_structured_with_name(original_address, postal_code) },
      
      # Strategy 2: Use cleaned address with postal code matching
      -> { geocode_with_nominatim(cleaned_address, postal_code) },
      
      # Strategy 3: Try with structured query (street + postal code)
      -> { geocode_structured(original_address, postal_code) },
      
      # Strategy 4: Try with just postal code and Berlin
      -> { geocode_by_postal_code(original_address, postal_code) }
    ]
    
    strategies.each do |strategy|
      result = strategy.call
      return result if result
    end
    
    nil
  end
  
  def self.extract_postal_code(address)
    match = address.match(/(\d{5})/)
    match ? match[1] : nil
  end
  
  def self.geocode_structured_with_name(address, postal_code)
    # Extract school name and street for structured geocoding
    # Format: "School Name, Street + Number, Postal Code"
    
    # Try to extract school name (everything before the first comma or before street pattern)
    name_match = address.match(/^([^,]+?)(?:\s+\d+.*?,\s*\d{5})/)
    street_match = address.match(/(\d+.*?),\s*(\d{5})/)
    
    return nil unless street_match && postal_code
    
    school_name = name_match ? name_match[1].strip : "School"
    street = street_match[1].strip
    
    # Create structured query with school name
    structured_query = "#{school_name}, #{street}, #{postal_code} Berlin, Deutschland"
    
    geocode_with_nominatim(structured_query, postal_code)
  end
  
  def self.geocode_structured(address, postal_code = nil)
    # Extract street and postal code for structured geocoding
    postal_match = address.match(/(\d{5})\s*Berlin/)
    street_match = address.match(/^([^,]+?)(?:\s+\d{5})/)
    
    return nil unless postal_match && street_match
    
    postal_code ||= postal_match[1]
    street = street_match[1].strip
    
    # Create structured query
    structured_query = "#{street}, #{postal_code} Berlin, Deutschland"
    
    geocode_with_nominatim(structured_query, postal_code)
  end
  
  def self.geocode_by_postal_code(address, postal_code = nil)
    # Extract postal code and try geocoding with just that
    postal_match = address.match(/(\d{5})/)
    return nil unless postal_match
    
    postal_code ||= postal_match[1]
    postal_query = "#{postal_code} Berlin, Deutschland"
    
    geocode_with_nominatim(postal_query, postal_code)
  end
  
  def self.geocode_with_nominatim(query, target_postal_code = nil)
    begin
      response = get('/search', {
        query: {
          q: query,
          format: 'json',
          limit: 10,  # Get more results to find postal code match
          addressdetails: 1,
          countrycodes: 'de'  # Limit to Germany for better results
        },
        headers: {
          'User-Agent' => 'SchoolTracker/1.0'
        }
      })
      
      if response.success? && response.parsed_response.is_a?(Array) && response.parsed_response.any?
        results = response.parsed_response
        
        # If we have a target postal code, find the first result that matches it
        if target_postal_code
          matching_result = results.find do |result|
            address_details = result['address'] || {}
            result_postal_code = address_details['postcode']
            result_postal_code == target_postal_code
          end
          result = matching_result if matching_result
        end
        
        # Fallback to first result if no postal code match or no target postal code
        result ||= results.first
        address_details = result['address'] || {}
        
        # Validate that we got a good result (in Berlin area)
        lat = result['lat'].to_f
        lon = result['lon'].to_f
        
        # Check if coordinates are in Berlin area (rough bounds)
        if lat.between?(52.3, 52.7) && lon.between?(13.0, 13.8)
          {
            latitude: lat,
            longitude: lon,
            address: result['display_name'],
            display_name: result['display_name'],
            postal_code: address_details['postcode'],
            district: address_details['suburb'] || address_details['city_district'] || address_details['county'],
            street: [address_details['road'], address_details['house_number']].compact.join(' '),
            city: address_details['city'] || address_details['town'] || address_details['village'],
            country: address_details['country']
          }
        else
          nil
        end
      else
        nil
      end
    rescue => e
      Rails.logger.error "Geocoding failed for query '#{query}': #{e.message}"
      nil
    end
  end
  
  def self.reverse_geocode(latitude, longitude)
    return nil if latitude.blank? || longitude.blank?
    
    begin
      response = get('/reverse', {
        query: {
          lat: latitude,
          lon: longitude,
          format: 'json',
          addressdetails: 1
        },
        headers: {
          'User-Agent' => 'SchoolTracker/1.0'
        }
      })
      
      if response.success? && response.parsed_response.is_a?(Hash)
        result = response.parsed_response
        
        {
          address: result['display_name'],
          latitude: result['lat'].to_f,
          longitude: result['lon'].to_f
        }
      else
        nil
      end
    rescue => e
      Rails.logger.error "Reverse geocoding failed for coordinates (#{latitude}, #{longitude}): #{e.message}"
      nil
    end
  end
end
