class School < ApplicationRecord
  has_many :matches, dependent: :destroy
  has_many :subscriptions, dependent: :destroy
  has_many :users, through: :subscriptions
  has_many :school_tags, dependent: :destroy
  has_many :tags, through: :school_tags
  has_many :comments, dependent: :destroy
  has_many :demand_statistics, dependent: :destroy
  belongs_to :school_type, optional: true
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
  after_create :geocode_address, if: :address_present?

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
      # Otherwise, use school_type's degrees
      school_type&.degrees || []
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
  # Get most recent demand statistic for current school year
  def current_demand
    demand_statistics.recent.first
  end
  
  # Check if school has any demand data
  def has_demand_data?
    demand_statistics.exists?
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
    extracted_date = OpenHouseDateExtractor.extract_date(website)

    return nil unless extracted_date.is_a?(Date)
    return nil if open_school_date.present? && extracted_date <= Date.parse(open_school_date)

    update!(open_school_date: extracted_date)
  end
  
  # Geocoding methods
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
      
      # Update spatial location point
      update_location_point
      Rails.logger.info "Successfully geocoded school #{id}: #{result[:latitude]}, #{result[:longitude]}"
      Rails.logger.info "Updated address to: #{result[:address]}"
      Rails.logger.info "Geodata: #{result[:postal_code]}, #{result[:district]}, #{result[:street]}, #{result[:city]}, #{result[:country]}"
    else
      Rails.logger.warn "Failed to geocode address for school #{id}: #{address}"
    end
  rescue => e
    Rails.logger.error "Geocoding error for school #{id}: #{e.message}"
  end
  
  def address_present?
    address.present?
  end
  
  def coordinates_present?
    latitude.present? && longitude.present?
  end
  
  def coordinates
    return nil unless coordinates_present?
    { latitude: latitude, longitude: longitude }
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
  
  def location_point
    return nil unless location.present?
    { x: location.x, y: location.y }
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
end
