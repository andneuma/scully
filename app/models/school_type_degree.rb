class SchoolTypeDegree < ApplicationRecord
  belongs_to :school_type
  belongs_to :degree
  
  validates :school_type_id, uniqueness: { scope: :degree_id }
end