require 'rails_helper'

RSpec.describe Comment, type: :model do
  let(:school) { create(:school) }
  let(:user) { create(:user) }
  let(:comment) { build(:comment, school: school, user: user) }

  describe 'associations' do
    it { should belong_to(:school) }
    it { should belong_to(:user) }
    it { should belong_to(:parent).class_name('Comment').optional }
    it { should have_many(:replies).class_name('Comment').with_foreign_key('parent_id').dependent(:destroy) }
    it { should have_many(:comment_votes).dependent(:destroy) }
  end

  describe 'cascading deletes' do
    let(:other_user) { create(:user) }
    let!(:parent_comment) { create(:comment, school: school, user: user) }
    let!(:reply1) { create(:comment, school: school, user: user, parent: parent_comment) }
    let!(:reply2) { create(:comment, school: school, user: user, parent: parent_comment) }
    let!(:nested_reply) { create(:comment, school: school, user: user, parent: reply1) }
    let!(:vote1) { create(:comment_vote, comment: parent_comment, user: other_user) }
    let!(:vote2) { create(:comment_vote, comment: reply1, user: other_user) }

    it 'deletes all replies when parent comment is deleted' do
      expect(Comment.count).to eq(4) # parent + 3 replies
      expect(CommentVote.count).to eq(2) # 2 votes
      
      parent_comment.destroy
      
      expect(Comment.count).to eq(0) # all deleted
      expect(CommentVote.count).to eq(0) # all votes deleted
    end

    it 'deletes nested replies when intermediate comment is deleted' do
      expect(Comment.count).to eq(4) # parent + 3 replies
      
      reply1.destroy # This should also delete nested_reply
      
      expect(Comment.count).to eq(2) # parent + reply2 only
      expect(Comment.exists?(nested_reply.id)).to be false
    end
  end

  describe 'validations' do
    it { should validate_presence_of(:title) }
    it { should validate_length_of(:title).is_at_least(3).is_at_most(100) }
    it { should validate_presence_of(:content) }
    it { should validate_length_of(:content).is_at_least(10).is_at_most(1000) }
  end

  describe 'scopes' do
    let!(:top_level_comment) { create(:comment, school: school, user: user, parent: nil) }
    let!(:reply_comment) { create(:comment, school: school, user: user, parent: top_level_comment) }

    describe '.top_level' do
      it 'returns only top-level comments' do
        expect(Comment.top_level).to include(top_level_comment)
        expect(Comment.top_level).not_to include(reply_comment)
      end
    end

    describe '.recent' do
      it 'orders comments by created_at desc' do
        expect(Comment.recent.first).to eq(reply_comment)
        expect(Comment.recent.last).to eq(top_level_comment)
      end
    end
  end

  describe 'voting methods' do
    let(:other_user) { create(:user) }
    let!(:thumbs_up_vote) { create(:comment_vote, comment: comment, user: other_user, vote_type: 1) }
    let!(:thumbs_down_vote) { create(:comment_vote, comment: comment, user: user, vote_type: -1) }

    describe '#thumbs_up_count' do
      it 'returns count of thumbs up votes' do
        expect(comment.thumbs_up_count).to eq(1)
      end
    end

    describe '#thumbs_down_count' do
      it 'returns count of thumbs down votes' do
        expect(comment.thumbs_down_count).to eq(1)
      end
    end

    describe '#net_score' do
      it 'returns thumbs up minus thumbs down' do
        expect(comment.net_score).to eq(0)
      end
    end

    describe '#voted_by?' do
      it 'returns true if user has voted' do
        expect(comment.voted_by?(other_user)).to be true
        expect(comment.voted_by?(user)).to be true
      end

      it 'returns false if user has not voted' do
        new_user = create(:user)
        expect(comment.voted_by?(new_user)).to be false
      end

      it 'returns false if user is nil' do
        expect(comment.voted_by?(nil)).to be false
      end
    end

    describe '#vote_by_user' do
      it 'returns the vote by user' do
        expect(comment.vote_by_user(other_user)).to eq(thumbs_up_vote)
        expect(comment.vote_by_user(user)).to eq(thumbs_down_vote)
      end

      it 'returns nil if user has not voted' do
        new_user = create(:user)
        expect(comment.vote_by_user(new_user)).to be_nil
      end
    end

    describe '#can_be_voted_by?' do
      it 'returns false for comment author' do
        expect(comment.can_be_voted_by?(comment.user)).to be false
      end

      it 'returns false if user has already voted' do
        expect(comment.can_be_voted_by?(other_user)).to be false
      end

      it 'returns true for other users who have not voted' do
        new_user = create(:user)
        expect(comment.can_be_voted_by?(new_user)).to be true
      end

      it 'returns false if user is nil' do
        expect(comment.can_be_voted_by?(nil)).to be false
      end
    end
  end
end
