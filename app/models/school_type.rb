class SchoolType < ApplicationRecord
  has_many :schools, dependent: :restrict_with_error
  has_many :school_type_degrees, dependent: :destroy
  has_many :degrees, through: :school_type_degrees

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :name, length: { minimum: 2, maximum: 100 }
  validates :text, presence: true

  scope :by_name, -> { order(:name) }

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
end
