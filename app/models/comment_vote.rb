class CommentVote < ApplicationRecord
  belongs_to :comment
  belongs_to :user
  
  validates :vote_type, inclusion: { in: [1, -1] }
  validates :user_id, uniqueness: { scope: :comment_id }
  
  scope :thumbs_up, -> { where(vote_type: 1) }
  scope :thumbs_down, -> { where(vote_type: -1) }
end
