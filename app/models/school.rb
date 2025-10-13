class School < ApplicationRecord
  # Fallback keywords for open house date scraping when school_websites_open_school is empty
  FALLBACK_OPEN_HOUSE_LOCATIONS = [
    "Aktuelles",
    "Termine", 
    "Kalender",
    "Veranstaltungen",
    "Events",
    "Tag-der-offenen-Tuer",
    "Tag-der-offenen-Tür"
  ].freeze

  has_many :matches, dependent: :destroy
  has_many :subscriptions, dependent: :destroy
  has_many :users, through: :subscriptions
  has_many :school_tags, dependent: :destroy
  has_many :tags, through: :school_tags
  has_many :comments, dependent: :destroy
  has_many :demand_statistics, dependent: :destroy
  has_many :personal_notes, dependent: :destroy
  has_many :school_degrees, dependent: :destroy
  has_many :degrees, through: :school_degrees
  has_many :school_school_types, dependent: :destroy
  has_many :school_types, through: :school_school_types
  has_rich_text :information
  has_rich_text :self_portrait
  # Note: students_stats and teachers_stats now stored in JSONB columns
  # (students_stats_data, teachers_stats_data) for better performance and flexibility

  # Serialize degrees_override as an array of degree IDs
  # This allows individual schools to override their school_type's default degrees
  # Example: school.degrees_override = ['Abitur', 'MSA'] or [1, 2]
  serialize :degrees_override, coder: JSON, type: Array

  validates :name, presence: true
  validates :school_website, presence: true, format: { with: URI::RFC2396_PARSER.make_regexp(%w[http https]) }
  validates :address, presence: true
  # school_base_data_website: URL to school's detail page on source website (for low-effort importer)
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }, allow_blank: true
  validates :telephone, format: { with: /\A[\+]?[0-9\s\-\(\)]{7,}\z/ }, allow_blank: true
  validates :open_school_date, format: { 
    with: /\A\d{4}-\d{2}-\d{2}\z/, 
    message: "must be in YYYY-MM-DD format" 
  }, allow_blank: true
  
  validates :latitude, :longitude, numericality: { 
    greater_than_or_equal_to: -90, 
    less_than_or_equal_to: 90 
  }, allow_blank: true
  validates :students_count, numericality: { 
    greater_than_or_equal_to: 0 
  }, allow_blank: true
  validates :teachers_count, numericality: { 
    greater_than_or_equal_to: 0 
  }, allow_blank: true
  
  # Berlin school ID validation (format: 2 digits - 1 letter - 2 digits, e.g., 06K11, 09P09)
  validates :berlin_school_id, format: { 
    with: /\A\d{2}[A-Z]\d{2}\z/, 
    message: "must be in format 2 digits, 1 letter, 2 digits (e.g., 06K11)" 
  }, allow_blank: true, uniqueness: { allow_blank: true }
  
  # Custom validation for school_websites_open_school URLs
  validate :validate_school_websites_open_school_urls

  scope :no_upcoming_date, -> { 
    where('open_school_date IS NULL OR open_school_date < ?', Date.current.strftime('%Y-%m-%d')) 
  }
  
  scope :federal, -> { where(federal: true) }
  scope :non_federal, -> { where(federal: false) }
  
  # Spatial scopes for map-based queries
  scope :with_coordinates, -> { where.not(latitude: nil, longitude: nil) }
  scope :within_bounds, ->(bounds) {
    where(
      latitude: bounds[:south]..bounds[:north],
      longitude: bounds[:west]..bounds[:east]
    )
  }
  
  scope :nearby, ->(lat, lng, radius_km = 5) {
    # Haversine formula for distance calculation
    distance_sql = <<-SQL
      (6371 * acos(
        cos(radians(?)) * 
        cos(radians(latitude)) * 
        cos(radians(longitude) - radians(?)) + 
        sin(radians(?)) * 
        sin(radians(latitude))
      ))
    SQL
    
    where("#{distance_sql} <= ?", lat, lng, lat, radius_km)
  }
  
  scope :by_school_type, ->(type_id) { where(school_type_id: type_id) }
  scope :by_district, ->(district) { where(district: district) }
  scope :search_by_name, ->(query) { where("name ILIKE ?", "%#{query}%") }
  
  # Geocoding callbacks
  after_save :geocode_address, if: :saved_change_to_address?
  after_create :geocode_address, if: :address_present_and_not_saved_change?

  def recent_matches
    matches.where('found_at > ?', 1.week.ago).order(found_at: :desc)
  end

  def tag_names
    tags.pluck(:name)
  end

  def tag_names=(names)
    # Handle both string and array inputs
    if names.is_a?(String)
      names = names.split(',').map(&:strip).reject(&:blank?)
    end
    
    tag_objects = names.reject(&:blank?).map { |name| Tag.find_or_create_by(name: name.strip.downcase) }
    self.tags = tag_objects
  end

  # Access degrees through school_type or override
  def available_degrees
    # If degrees_override is set and not empty, use it
    if degrees_override.present? && degrees_override.is_a?(Array) && degrees_override.any?
      Degree.where(id: degrees_override)
    else
      # Use the school's direct degree associations
      degrees
    end
  end
  
  # Set degrees override by degree IDs or abbreviations
  def degrees_override=(value)
    if value.blank?
      write_attribute(:degrees_override, [])
      return
    end
    
    # Handle array of IDs or abbreviations
    if value.is_a?(Array)
      degree_ids = value.map do |item|
        if item.is_a?(Integer) || item.to_s.match?(/^\d+$/)
          item.to_i
        else
          # Assume it's an abbreviation
          Degree.find_by(abbreviation: item)&.id
        end
      end.compact
      write_attribute(:degrees_override, degree_ids)
    else
      write_attribute(:degrees_override, [])
    end
  end
  
  # Check if school has custom degrees override
  def has_degrees_override?
    degrees_override.present? && degrees_override.is_a?(Array) && degrees_override.any?
  end
  
  # Demand statistics helpers
  # Get current school year (e.g., "25/26")
  def current_school_year
    current_year = Date.current.year
    next_year = current_year + 1
    "#{current_year.to_s.last(2)}/#{next_year.to_s.last(2)}"
  end

  # Get most recent demand statistic for current school year
  def current_demand
    if demand_statistics.loaded?
      demand_statistics.select { |ds| ds.school_year == current_school_year }.max_by(&:id)
    else
      demand_statistics.recent.first
    end
  end
  
  # Check if school has any demand data
  def has_demand_data?
    if demand_statistics.loaded?
      demand_statistics.any?
    else
      demand_statistics.exists?
    end
  end
  
  # Display methods for presentation
  def display_students_count
    if students_count.present? && students_count > 0
      students_count
    else
      I18n.t('schools.table.not_available')
    end
  end

  def display_teachers_count
    if teachers_count.present? && teachers_count > 0
      teachers_count
    else
      I18n.t('schools.table.not_available')
    end
  end
  
  def student_teacher_ratio
    return I18n.t('schools.table.not_available') unless students_count.present? && students_count > 0 && teachers_count.present? && teachers_count > 0
    
    # Calculate the ratio as students per teacher
    ratio = (students_count.to_f / teachers_count).round
    "1/#{ratio}"
  end

  def display_district
    district.presence || I18n.t('schools.table.not_available')
  end

  def display_school_type
    school_type&.name || I18n.t('schools.table.unknown')
  end

  # Extract open house date from the school's website and update if newer
  def extract_open_house_date
    # First try the main school website
    extracted_date = try_extract_from_url(school_website)
    
    # If no date found and school_websites_open_school is empty, try fallback URLs
    if extracted_date.nil? && (school_websites_open_school.blank? || school_websites_open_school.empty?)
      extracted_date = try_fallback_urls
    end
    
    # If still no date found, try the specific open school URLs if they exist
    if extracted_date.nil? && school_websites_open_school.present?
      school_websites_open_school.each do |url|
        extracted_date = try_extract_from_url(url)
        break if extracted_date.present?
      end
    end

    return nil unless extracted_date.is_a?(Date)
    return nil if open_school_date.present? && extracted_date <= Date.parse(open_school_date)

    update!(open_school_date: extracted_date)
  end

  # Trigger open house date extraction using the OpenHouseDateExtractor service
  def fetch_open_house_date
    return nil unless school_website.present? || school_base_data_website.present?
    
    begin
      # Try main school website first
      extracted_date = school_website.present? ? OpenHouseDateExtractor.extract_date(school_website) : nil
      
      # If no date found and we have a base data website, try that too
      if extracted_date.blank? && school_base_data_website.present?
        extracted_date = OpenHouseDateExtractor.extract_date(school_base_data_website)
      end
      
      if extracted_date.present?
        # Convert string date to Date object if needed
        date_object = extracted_date.is_a?(String) ? Date.parse(extracted_date) : extracted_date
        
        # Only update if the new date is newer than the current one
        if open_school_date.blank? || date_object > Date.parse(open_school_date)
          update_column(:open_school_date, date_object)
          return date_object
        else
          Rails.logger.info "School #{name}: New date #{date_object} is not newer than existing #{open_school_date}"
          return nil
        end
      else
        Rails.logger.info "School #{name}: No open house date found"
        return nil
      end
      
    rescue => e
      Rails.logger.error "Failed to fetch open house date for #{name}: #{e.message}"
      nil
    end
  end

  def coordinates_present?
    latitude.present? && longitude.present?
  end

  # Get all data sources for this school
  def all_data_sources
    sources = []
    
    # Add main Berlin school directory URL
    if id.present?
      sources << "https://www.bildung.berlin.de/Schulverzeichnis/Schulportrait.aspx?IDSchulzweig=#{id}"
    end
    
    # Add school_websites_sources
    sources += school_websites_sources if school_websites_sources.present?
    
    # Add demand statistics scraping URLs (these are the important ones!)
    demand_sources = [
      'https://www.sekundarschulen-berlin.de/nachfrage',
      'https://www.gymnasium-berlin.net/nachfrage'
    ]
    sources += demand_sources
    
    # Remove duplicates and return
    sources.uniq.compact
  end

  def coordinates
    return nil unless coordinates_present?
    { latitude: latitude, longitude: longitude }
  end

  def geocode_address
    return unless address.present?
    
    Rails.logger.info "Geocoding address for school #{id}: #{address}"
    
    result = GeocoderService.geocode(address)
    
    if result
      update_columns(
        latitude: result[:latitude],
        longitude: result[:longitude],
        address: result[:address],
        postal_code: result[:postal_code],
        district: result[:district],
        street: result[:street],
        city: result[:city],
        country: result[:country]
      )
    else
      Rails.logger.warn "Geocoding failed for address: #{address}"
    end
  end

  def validate_school_websites_open_school_urls
    return if school_websites_open_school.blank?
    
    invalid_urls = school_websites_open_school.reject(&:valid_url?)
    
    if invalid_urls.any?
      errors.add(:school_websites_open_school, I18n.t('forms.invalid_urls', urls: invalid_urls.join(', ')))
    end
  end

  def formatted_address
    return address if address.present?
    
    address_parts = []
    address_parts << street if street.present?
    
    if postal_code.present? && city.present?
      address_parts << "#{postal_code} #{city}"
    elsif city.present?
      address_parts << city
    elsif postal_code.present?
      address_parts << postal_code
    end
    
    address_parts << district if district.present?
    address_parts << country if country.present?
    
    address_parts.join(', ')
  end

  def formatted_address_from_components
    address_parts = []
    address_parts << street if street.present?
    
    if postal_code.present? && city.present?
      address_parts << "#{postal_code} #{city}"
    elsif city.present?
      address_parts << city
    elsif postal_code.present?
      address_parts << postal_code
    end
    
    address_parts.join(', ')
  end

  def simple_address
    address_parts = []
    address_parts << street if street.present?
    
    if postal_code.present? && city.present?
      address_parts << "#{postal_code} #{city}"
    elsif city.present?
      address_parts << city
    elsif postal_code.present?
      address_parts << postal_code
    end
    
    address_parts.join(', ')
  end

  def address_present_and_not_saved_change?
    address.present? && !saved_change_to_address?
  end

  def school_type_names
    school_types.pluck(:name)
  end

  def school_type_ids
    school_types.pluck(:id)
  end

  private

  def try_extract_from_url(url)
    return nil if url.blank?
    
    begin
      OpenHouseDateExtractor.extract_date(url)
    rescue => e
      Rails.logger.warn "Failed to extract date from #{url}: #{e.message}"
      nil
    end
  end

  def try_fallback_urls
    return nil if school_website.blank?
    
    base_url = school_website.chomp('/')
    
    FALLBACK_OPEN_HOUSE_LOCATIONS.each do |keyword|
      fallback_url = "#{base_url}/#{keyword}"
      
      begin
        Rails.logger.info "Trying fallback URL: #{fallback_url}"
        extracted_date = try_extract_from_url(fallback_url)
        
        if extracted_date.present?
          Rails.logger.info "✅ Found date using fallback keyword '#{keyword}': #{extracted_date}"
          return extracted_date
        end
      rescue => e
        Rails.logger.debug "Fallback URL #{fallback_url} failed: #{e.message}"
        # Continue to next keyword - we don't care about 404s or other errors
      end
    end
    
    nil
  end
  
  def address_present?
    address.present?
  end
  
  # Spatial methods
  def distance_to(other_lat, other_lng)
    return nil unless coordinates_present?
    
    # Haversine formula for distance calculation
    lat1_rad = latitude * Math::PI / 180
    lat2_rad = other_lat * Math::PI / 180
    delta_lat = (other_lat - latitude) * Math::PI / 180
    delta_lng = (other_lng - longitude) * Math::PI / 180
    
    a = Math.sin(delta_lat / 2) ** 2 + 
        Math.cos(lat1_rad) * Math.cos(lat2_rad) * 
        Math.sin(delta_lng / 2) ** 2
    c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a))
    
    6371 * c # Earth's radius in kilometers
  end
  
  def update_location_point
    return unless coordinates_present?
    
    ActiveRecord::Base.connection.execute(
      "UPDATE schools SET location = POINT(#{longitude}, #{latitude}) WHERE id = #{id}"
    )
  end
  
  public
  
  def has_abitur?
    # Query for Abitur degree instead of using a flag
    abitur_degree = Degree.find_by(abbreviation: 'Abitur')
    return false unless abitur_degree
    degrees.include?(abitur_degree)
  end
  
  def location_point
    return nil unless location.present?
    { x: location.x, y: location.y }
  end
end
