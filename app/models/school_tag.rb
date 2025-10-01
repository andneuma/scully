class SchoolTag < ApplicationRecord
  belongs_to :school
  belongs_to :tag

  validates :school_id, uniqueness: { scope: :tag_id }
end
