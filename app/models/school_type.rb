class SchoolType < ApplicationRecord
  has_many :schools, dependent: :restrict_with_error
  has_many :school_type_degrees, dependent: :destroy
  has_many :degrees, through: :school_type_degrees

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :name, length: { minimum: 2, maximum: 100 }
  validates :text, presence: true

  scope :by_name, -> { order(:name) }

  def display_name
    name
  end
end
