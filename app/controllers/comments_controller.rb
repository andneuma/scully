class CommentsController < ApplicationController
  before_action :require_login
  before_action :set_school
  before_action :set_comment, only: [:destroy, :vote, :unvote]

  def create
    @comment = @school.comments.build(comment_params)
    @comment.user = current_user

    if @comment.save
      redirect_to @school, notice: t('schools.created_successfully')
    else
      error_message = @comment.errors.full_messages.join(', ')
      redirect_to @school, alert: "#{t('schools.create_failed')}: #{error_message}"
    end
  end

  def destroy
    if @comment.user == current_user
      @comment.destroy
      redirect_to @school, notice: t('schools.deleted_successfully')
    else
      redirect_to @school, alert: t('schools.delete_failed')
    end
  end

  def vote
    vote_type = params[:vote_type].to_i
    return redirect_to @school, alert: t('schools.invalid_vote') unless [1, -1].include?(vote_type)

    # Prevent self-voting
    if @comment.user == current_user
      return redirect_to @school, alert: t('schools.cannot_vote_own_comment')
    end

    existing_vote = @comment.vote_by_user(current_user)
    
    if existing_vote
      if existing_vote.vote_type == vote_type
        # Toggle: remove vote
        existing_vote.destroy
        redirect_to @school, notice: t('schools.vote_removed')
      else
        # Change vote
        existing_vote.update(vote_type: vote_type)
        redirect_to @school, notice: t('schools.vote_updated')
      end
    else
      # Create new vote
      @comment.comment_votes.create(user: current_user, vote_type: vote_type)
      redirect_to @school, notice: t('schools.vote_recorded')
    end
  end

  def unvote
    vote = @comment.vote_by_user(current_user)
    if vote
      vote.destroy
      redirect_to @school, notice: t('schools.vote_removed')
    else
      redirect_to @school, alert: t('schools.no_vote_to_remove')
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
