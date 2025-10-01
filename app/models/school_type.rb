class SchoolType < ApplicationRecord
  has_many :schools, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: { case_sensitive: false }
  validates :name, length: { minimum: 2, maximum: 100 }
  validates :text, presence: true
  validates :federal, inclusion: { in: [true, false] }

  scope :federal, -> { where(federal: true) }
  scope :state, -> { where(federal: false) }
  scope :by_name, -> { order(:name) }

  def display_name
    federal? ? "#{name} (Bund)" : name
  end
end
