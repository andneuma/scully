class Match < ApplicationRecord
  belongs_to :school

  validates :phrase, presence: true
  validates :url, presence: true
  validates :found_at, presence: true

  scope :unnotified, -> { where(notified: false) }
  scope :recent, -> { where('found_at > ?', 1.week.ago) }

  def mark_as_notified!
    update!(notified: true)
  end
end
