class School < ApplicationRecord
  has_many :matches, dependent: :destroy
  has_many :subscriptions, dependent: :destroy
  has_many :users, through: :subscriptions
  has_many :school_tags, dependent: :destroy
  has_many :tags, through: :school_tags
  belongs_to :school_type, optional: true

  validates :name, presence: true
  validates :website, presence: true, format: { with: URI::RFC2396_PARSER.make_regexp(%w[http https]) }
  validates :address, presence: true
  validates :open_school_date, format: { 
    with: /\A\d{4}-\d{2}-\d{2}\z/, 
    message: "must be in YYYY-MM-DD format" 
  }, allow_blank: true

  scope :no_upcoming_date, -> { 
    where('open_school_date IS NULL OR open_school_date < ?', Date.current.strftime('%Y-%m-%d')) 
  }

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
end
