class School < ApplicationRecord
  has_many :matches, dependent: :destroy
  has_many :subscriptions, dependent: :destroy
  has_many :users, through: :subscriptions

  validates :name, presence: true
  validates :website, presence: true, format: { with: URI::RFC2396_PARSER.make_regexp(%w[http https]) }
  validates :address, presence: true

  def recent_matches
    matches.where('found_at > ?', 1.week.ago).order(found_at: :desc)
  end
end
