class School < ApplicationRecord
  has_many :matches, dependent: :destroy
  has_many :subscriptions, dependent: :destroy
  has_many :users, through: :subscriptions
  has_many :school_tags, dependent: :destroy
  has_many :tags, through: :school_tags
  has_many :comments, dependent: :destroy
  belongs_to :school_type, optional: true
  has_rich_text :information
  has_rich_text :self_portrait
  has_rich_text :students_stats

  validates :name, presence: true
  validates :website, presence: true, format: { with: URI::RFC2396_PARSER.make_regexp(%w[http https]) }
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

  scope :no_upcoming_date, -> { 
    where('open_school_date IS NULL OR open_school_date < ?', Date.current.strftime('%Y-%m-%d')) 
  }
  
  scope :federal, -> { where(federal: true) }
  scope :non_federal, -> { where(federal: false) }
  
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
end
