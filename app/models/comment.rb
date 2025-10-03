class Comment < ApplicationRecord
  belongs_to :school
  belongs_to :user
  belongs_to :parent, class_name: 'Comment', optional: true
  has_many :replies, class_name: 'Comment', foreign_key: 'parent_id', dependent: :destroy
  has_many :comment_votes, dependent: :destroy
  
  validates :title, presence: true, length: { minimum: 3, maximum: 100 }
  validates :content, presence: true, length: { minimum: 10, maximum: 1000 }
  
  scope :top_level, -> { where(parent_id: nil) }
  scope :recent, -> { order(created_at: :desc) }
  
  def thumbs_up_count
    comment_votes.where(vote_type: 1).count
  end
  
  def thumbs_down_count
    comment_votes.where(vote_type: -1).count
  end
  
  def net_score
    thumbs_up_count - thumbs_down_count
  end
  
  def voted_by?(user)
    return false unless user
    comment_votes.exists?(user: user)
  end
  
  def vote_by_user(user)
    return nil unless user
    comment_votes.find_by(user: user)
  end
  
  def can_be_voted_by?(user)
    return false unless user
    user != self.user && !voted_by?(user)
  end
end
