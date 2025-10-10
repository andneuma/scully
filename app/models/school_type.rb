class SchoolType < ApplicationRecord
  has_many :schools, dependent: :restrict_with_error
  has_many :school_type_degrees, dependent: :destroy
  has_many :degrees, through: :school_type_degrees

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :name, length: { minimum: 2, maximum: 100 }
  validates :text, presence: true

  scope :by_name, -> { order(:name) }

  # Maps detailed Berlin school types to broader, consolidated categories
  # School types not in this mapping will be skipped during import
  SCHOOL_TYPE_MAPPING = {
    # Gymnasien → Gymnasium
    'Gymnasien' => 'Gymnasium',
    'Gymnasium' => 'Gymnasium',
    
    # Integrierte Sekundarschule → Integrierte Sekundarschule (ISS)
    'Integrierte Sekundarschule' => 'Integrierte Sekundarschule (ISS)',
    'Integrierte Sekundarschule (ohne gymnasialer Oberstufe)' => 'Integrierte Sekundarschule (ISS)',
    'Sekundarschule mit gymnasialer Oberstufe' => 'Integrierte Sekundarschule (ISS)',
    
    # Grundschule (keep as is)
    'Grundschule' => 'Grundschule',
    
    # Gemeinschaftsschule (keep as is)
    'Gemeinschaftsschule' => 'Gemeinschaftsschule',
    
    # Förderschulen → Förderschule (consolidate all types)
    'Förderschwerp.  -Lernen' => 'Förderschule',
    'Förderschwerp. - Geistige Entwicklung' => 'Förderschule',
    'Förderschwerp.  - Übrige' => 'Förderschule',
    'Förderschule' => 'Förderschule',
    
    # Berufliche Schulen
    'Berufliches Gymnasium' => 'Berufliches Gymnasium',
    'Berufsoberschule' => 'Berufsoberschule',
    'Fachoberschule' => 'Fachoberschule',
    'Fachschule' => 'Fachschule',
    
    # Berufsschule (consolidate with sonderpäd.)
    'Berufsschule' => 'Berufsschule',
    'Berufsschule mit sonderpäd. Aufgaben' => 'Berufsschule',
    
    # Berufsfachschule (include Wirtschafts- u. Verwaltungsschule)
    'Berufsfachschule' => 'Berufsfachschule',
    'Wirtschafts- u. Verwaltungsschule' => 'Berufsfachschule',
    
    # Freie Waldorfschule (keep as is)
    'Freie Waldorfschule' => 'Freie Waldorfschule'
    
    # EXCLUDED (not in mapping, will be skipped):
    # - Kosmetikschule
    # - Sonstige Ergänzungsschule
    # - Schulpraktisches Seminar
    # - Zweiter Bildungsweg
    # - Heilpraktikerschule
    # - Künstlerische Schule
    # - Ausländische Schule
    # - Sprachenschule
  }.freeze

  # Color palette for school types (hex values)
  # Lighter colors spread across the color wheel
  COLOR_PALETTE = {
    'Grundschule' => '#A5D6A7',                    # Light Green (120°)
    'Gymnasium' => '#90CAF9',                       # Light Blue (210°)
    'Integrierte Sekundarschule (ISS)' => '#FFB74D', # Light Orange (30°)
    'Gemeinschaftsschule' => '#CE93D8',            # Light Purple (300°)
    'Förderschule' => '#EF9A9A',                   # Light Red (0°)
    'Berufliche Schule' => '#BCAAA4',              # Light Brown (20°)
    'Oberstufenzentrum (OSZ)' => '#B0BEC5',        # Light Blue Grey (200°)
    'Fachschule' => '#80DEEA',                     # Light Cyan (180°)
    'Berufsfachschule' => '#424242',               # Very Dark Grey (neutral)
    'Berufsoberschule' => '#E0E0E0',               # Very Light Grey (neutral)
    'Freie Waldorfschule' => '#FFF59D',            # Light Yellow (60°)
    'Montessorischule' => '#FFAB91',               # Light Deep Orange (15°)
    'Kolleg' => '#9FA8DA'                          # Light Indigo (240°)
  }.freeze

  def display_name
    name
  end
  
  # Get color for this school type
  # Returns hex color or default powder-blue if not in palette
  def color
    COLOR_PALETTE[name] || '#9eadc8' # Default to powder-blue
  end
  
  # Get contrasting text color (white or black) based on background
  def text_color
    # Convert hex to RGB
    hex = color.delete('#')
    r = hex[0..1].to_i(16)
    g = hex[2..3].to_i(16)
    b = hex[4..5].to_i(16)
    
    # Calculate luminance (perceived brightness)
    luminance = (0.299 * r + 0.587 * g + 0.114 * b) / 255
    
    # Return white for dark colors, black for light colors
    luminance > 0.5 ? '#000000' : '#ffffff'
  end
  
  # Map a scraped school type to its consolidated version
  # Returns nil if the school type should be skipped
  def self.map_school_type(scraped_school_type)
    return nil if scraped_school_type.blank?
    
    mapped_type = SCHOOL_TYPE_MAPPING[scraped_school_type]
    
    if mapped_type.nil?
      puts "  ⊘ Skipping school type: '#{scraped_school_type}' (not in mapping)"
    end
    
    mapped_type
  end
  
  # Check if a school type should be imported
  def self.should_import?(scraped_school_type)
    !map_school_type(scraped_school_type).nil?
  end
  
  # Get all valid consolidated school types
  def self.consolidated_types
    SCHOOL_TYPE_MAPPING.values.uniq.sort
  end
end
