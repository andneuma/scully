require 'rails_helper'

RSpec.describe CommentVote, type: :model do
  let(:comment) { create(:comment) }
  let(:user) { create(:user) }
  let(:comment_vote) { build(:comment_vote, comment: comment, user: user) }

  describe 'associations' do
    it { should belong_to(:comment) }
    it { should belong_to(:user) }
  end

  describe 'validations' do
    it { should validate_inclusion_of(:vote_type).in_array([-1, 1]) }
    
    it 'validates uniqueness of user_id scoped to comment_id' do
      create(:comment_vote, comment: comment, user: user, vote_type: 1)
      duplicate_vote = build(:comment_vote, comment: comment, user: user, vote_type: -1)
      
      expect(duplicate_vote).not_to be_valid
      expect(duplicate_vote.errors[:user_id]).to include("has already been taken")
    end
  end

  describe 'vote_type values' do
    it 'allows vote_type 1 (thumbs up)' do
      comment_vote.vote_type = 1
      expect(comment_vote).to be_valid
    end

    it 'allows vote_type -1 (thumbs down)' do
      comment_vote.vote_type = -1
      expect(comment_vote).to be_valid
    end

    it 'rejects other vote_type values' do
      comment_vote.vote_type = 0
      expect(comment_vote).not_to be_valid
      expect(comment_vote.errors[:vote_type]).to include('is not included in the list')

      comment_vote.vote_type = 2
      expect(comment_vote).not_to be_valid
      expect(comment_vote.errors[:vote_type]).to include('is not included in the list')
    end
  end
end
