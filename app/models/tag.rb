class Tag < ApplicationRecord
  has_many :school_tags, dependent: :destroy
  has_many :schools, through: :school_tags

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :name, length: { minimum: 2, maximum: 50 }

  before_save :normalize_name

  scope :by_name, -> { order(:name) }
  scope :search, ->(query) { where("name ILIKE ?", "%#{query}%") }

  private

  def normalize_name
    self.name = name.strip.downcase
  end
end
