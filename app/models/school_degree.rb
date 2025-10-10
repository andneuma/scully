class SchoolDegree < ApplicationRecord
  belongs_to :school
  belongs_to :degree
  
  validates :school_id, uniqueness: { scope: :degree_id }
end
