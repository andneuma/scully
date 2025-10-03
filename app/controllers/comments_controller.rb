class CommentsController < ApplicationController
  before_action :require_login
  before_action :set_school
  before_action :set_comment, only: [:destroy, :vote, :unvote]

  def create
    @comment = @school.comments.build(comment_params)
    @comment.user = current_user

    if @comment.save
      redirect_to @school, notice: t('comments.created_successfully')
    else
      redirect_to @school, alert: t('comments.create_failed')
    end
  end

  def destroy
    if @comment.user == current_user
      @comment.destroy
      redirect_to @school, notice: t('comments.deleted_successfully')
    else
      redirect_to @school, alert: t('comments.delete_failed')
    end
  end

  def vote
    vote_type = params[:vote_type].to_i
    return redirect_to @school, alert: t('comments.invalid_vote') unless [1, -1].include?(vote_type)

    existing_vote = @comment.vote_by_user(current_user)
    
    if existing_vote
      existing_vote.update(vote_type: vote_type)
    else
      @comment.comment_votes.create(user: current_user, vote_type: vote_type)
    end

    redirect_to @school
  end

  def unvote
    vote = @comment.vote_by_user(current_user)
    if vote
      vote.destroy
      redirect_to @school, notice: t('comments.vote_removed')
    else
      redirect_to @school, alert: t('comments.no_vote_to_remove')
    end
  end

  private

  def set_school
    @school = School.find(params[:school_id])
  end

  def set_comment
    @comment = @school.comments.find(params[:id])
  end

  def comment_params
    params.require(:comment).permit(:title, :content, :parent_id)
  end
end
