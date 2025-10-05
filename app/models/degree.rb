class Degree < ApplicationRecord
  has_many :school_type_degrees, dependent: :destroy
  has_many :school_types, through: :school_type_degrees
  has_rich_text :description
  
  validates :abbreviation, presence: true, uniqueness: true
  validates :name, presence: true
end