class DemandStatistic < ApplicationRecord
  belongs_to :school
  
  validates :school_id, presence: true
  validates :school_year, presence: true, format: { with: /\A\d{2}\/\d{2}\z/, message: "must be in format YY/YY" }
  validates :available_spots, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :first_choices, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  
  # Ensure one record per school per year
  validates :school_id, uniqueness: { scope: :school_year }
  
  # Calculate demand ratio (percentage)
  # Returns the percentage of first choices compared to available spots
  # @return [Integer, nil] percentage rounded to nearest integer, or nil if data incomplete
  def demand_ratio
    return nil if available_spots.nil? || first_choices.nil? || available_spots.zero?
    ((first_choices.to_f / available_spots) * 100).round
  end
  
  # Check if demand exceeds supply
  # @return [Boolean, nil] true if oversubscribed, false otherwise, nil if data incomplete
  def oversubscribed?
    ratio = demand_ratio
    return nil if ratio.nil?
    ratio > 100
  end
  
  # Scopes
  scope :for_year, ->(year) { where(school_year: year) }
  scope :recent, -> { where(school_year: current_school_year) }
  scope :oversubscribed, -> { where("first_choices > available_spots") }
  
  # Helper to get current school year string
  # School year starts in August, so:
  # - Jan-Jul 2025 -> "24/25"
  # - Aug-Dec 2025 -> "25/26"
  # @return [String] school year in format "YY/YY"
  def self.current_school_year
    now = Date.today
    year = now.month >= 8 ? now.year : now.year - 1
    "#{year.to_s[2..3]}/#{(year + 1).to_s[2..3]}"
  end
end
