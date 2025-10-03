require 'rails_helper'

RSpec.describe CommentsController, type: :controller do
  let(:school) { create(:school) }
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }
  let!(:comment) { create(:comment, school: school, user: user) }

  before do
    session[:user_id] = user.id
  end

  describe 'POST #create' do
    context 'with valid parameters' do
      let(:valid_params) do
        {
          school_id: school.id,
          comment: {
            title: 'Test Comment',
            content: 'This is a test comment with enough content to pass validation'
          }
        }
      end

      it 'creates a new comment' do
        expect {
          post :create, params: valid_params
        }.to change(Comment, :count).by(1)
      end

      it 'assigns the comment to the current user' do
        post :create, params: valid_params
        expect(Comment.last.user).to eq(user)
      end

      it 'assigns the comment to the school' do
        post :create, params: valid_params
        expect(Comment.last.school).to eq(school)
      end

      it 'redirects to the school page with success notice' do
        post :create, params: valid_params
        expect(response).to redirect_to(school)
        expect(flash[:notice]).to eq(I18n.t('comments.created_successfully'))
      end
    end

    context 'with invalid parameters' do
      let(:invalid_params) do
        {
          school_id: school.id,
          comment: {
            title: 'A', # Too short
            content: 'Short' # Too short
          }
        }
      end

      it 'does not create a comment' do
        expect {
          post :create, params: invalid_params
        }.not_to change(Comment, :count)
      end

      it 'redirects to the school page with error alert' do
        post :create, params: invalid_params
        expect(response).to redirect_to(school)
        expect(flash[:alert]).to eq(I18n.t('comments.create_failed'))
      end
    end

    context 'when not logged in' do
      before { session[:user_id] = nil }

      it 'redirects to login' do
        post :create, params: { school_id: school.id, comment: { title: 'Test', content: 'Test content' } }
        expect(response).to redirect_to(login_path)
      end
    end
  end

  describe 'DELETE #destroy' do
    context 'when user owns the comment' do
      it 'deletes the comment' do
        expect {
          delete :destroy, params: { school_id: school.id, id: comment.id }
        }.to change(Comment, :count).by(-1)
      end

      it 'redirects to the school page with success notice' do
        delete :destroy, params: { school_id: school.id, id: comment.id }
        expect(response).to redirect_to(school)
        expect(flash[:notice]).to eq(I18n.t('comments.deleted_successfully'))
      end
    end

    context 'when user does not own the comment' do
      let!(:other_comment) { create(:comment, school: school, user: other_user) }

      it 'does not delete the comment' do
        expect {
          delete :destroy, params: { school_id: school.id, id: other_comment.id }
        }.not_to change(Comment, :count)
      end

      it 'redirects to the school page with error alert' do
        delete :destroy, params: { school_id: school.id, id: other_comment.id }
        expect(response).to redirect_to(school)
        expect(flash[:alert]).to eq(I18n.t('comments.delete_failed'))
      end
    end

    context 'when not logged in' do
      before { session[:user_id] = nil }

      it 'redirects to login' do
        delete :destroy, params: { school_id: school.id, id: comment.id }
        expect(response).to redirect_to(login_path)
      end
    end
  end

  describe 'POST #vote' do
    let(:other_comment) { create(:comment, school: school, user: other_user) }

    context 'with valid vote_type' do
      it 'creates a new vote' do
        expect {
          post :vote, params: { school_id: school.id, id: other_comment.id, vote_type: 1 }
        }.to change(CommentVote, :count).by(1)
      end

      it 'redirects to the school page with success notice' do
        post :vote, params: { school_id: school.id, id: other_comment.id, vote_type: 1 }
        expect(response).to redirect_to(school)
        expect(flash[:notice]).to eq(I18n.t('comments.vote_recorded'))
      end
    end

    context 'when user tries to vote on their own comment' do
      it 'does not create a vote' do
        expect {
          post :vote, params: { school_id: school.id, id: comment.id, vote_type: 1 }
        }.not_to change(CommentVote, :count)
      end

      it 'redirects with error message' do
        post :vote, params: { school_id: school.id, id: comment.id, vote_type: 1 }
        expect(response).to redirect_to(school)
        expect(flash[:alert]).to eq(I18n.t('comments.cannot_vote_own_comment'))
      end
    end

    context 'with invalid vote_type' do
      it 'does not create a vote' do
        expect {
          post :vote, params: { school_id: school.id, id: other_comment.id, vote_type: 0 }
        }.not_to change(CommentVote, :count)
      end

      it 'redirects with error message' do
        post :vote, params: { school_id: school.id, id: other_comment.id, vote_type: 0 }
        expect(response).to redirect_to(school)
        expect(flash[:alert]).to eq(I18n.t('comments.invalid_vote'))
      end
    end

    context 'when user has already voted' do
      before { create(:comment_vote, comment: other_comment, user: user, vote_type: 1) }

      it 'updates the existing vote' do
        expect {
          post :vote, params: { school_id: school.id, id: other_comment.id, vote_type: -1 }
        }.not_to change(CommentVote, :count)

        expect(other_comment.vote_by_user(user).vote_type).to eq(-1)
      end

      it 'redirects with success message' do
        post :vote, params: { school_id: school.id, id: other_comment.id, vote_type: -1 }
        expect(response).to redirect_to(school)
        expect(flash[:notice]).to eq(I18n.t('comments.vote_updated'))
      end
    end

    context 'when user toggles same vote' do
      before { create(:comment_vote, comment: other_comment, user: user, vote_type: 1) }

      it 'removes the vote' do
        expect {
          post :vote, params: { school_id: school.id, id: other_comment.id, vote_type: 1 }
        }.to change(CommentVote, :count).by(-1)
      end

      it 'redirects with success message' do
        post :vote, params: { school_id: school.id, id: other_comment.id, vote_type: 1 }
        expect(response).to redirect_to(school)
        expect(flash[:notice]).to eq(I18n.t('comments.vote_removed'))
      end
    end

    context 'when not logged in' do
      before { session[:user_id] = nil }

      it 'redirects to login' do
        post :vote, params: { school_id: school.id, id: other_comment.id, vote_type: 1 }
        expect(response).to redirect_to(login_path)
      end
    end
  end

  describe 'DELETE #unvote' do
    let(:other_comment) { create(:comment, school: school, user: other_user) }
    let!(:vote) { create(:comment_vote, comment: other_comment, user: user, vote_type: 1) }

    it 'removes the vote' do
      expect {
        delete :unvote, params: { school_id: school.id, id: other_comment.id }
      }.to change(CommentVote, :count).by(-1)
    end

      it 'redirects to the school page with success notice' do
        delete :unvote, params: { school_id: school.id, id: other_comment.id }
        expect(response).to redirect_to(school)
        expect(flash[:notice]).to eq(I18n.t('comments.vote_removed'))
      end

    context 'when user has not voted' do
      before { vote.destroy }

      it 'does not change vote count' do
        expect {
          delete :unvote, params: { school_id: school.id, id: other_comment.id }
        }.not_to change(CommentVote, :count)
      end

      it 'redirects with error message' do
        delete :unvote, params: { school_id: school.id, id: other_comment.id }
        expect(response).to redirect_to(school)
        expect(flash[:alert]).to eq(I18n.t('comments.no_vote_to_remove'))
      end
    end

    context 'when not logged in' do
      before { session[:user_id] = nil }

      it 'redirects to login' do
        delete :unvote, params: { school_id: school.id, id: other_comment.id }
        expect(response).to redirect_to(login_path)
      end
    end
  end
end
