module GeocoderService
  include HTTParty
  
  base_uri 'https://nominatim.openstreetmap.org'
  
  def self.geocode(address)
    return nil if address.blank?
    
    begin
      response = get('/search', {
        query: {
          q: address,
          format: 'json',
          limit: 1,
          addressdetails: 1
        },
        headers: {
          'User-Agent' => 'SchoolTracker/1.0'
        }
      })
      
      if response.success? && response.parsed_response.is_a?(Array) && response.parsed_response.any?
        result = response.parsed_response.first
        
        {
          latitude: result['lat'].to_f,
          longitude: result['lon'].to_f,
          address: result['display_name'],
          display_name: result['display_name']
        }
      else
        nil
      end
    rescue => e
      Rails.logger.error "Geocoding failed for address '#{address}': #{e.message}"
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
