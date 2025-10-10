class SchoolSchoolType < ApplicationRecord
  belongs_to :school
  belongs_to :school_type

  validates :school_id, uniqueness: { scope: :school_type_id }
end
