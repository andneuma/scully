class PersonalNotesController < ApplicationController
  before_action :require_login, except: [:show]
  before_action :set_school
  before_action :set_personal_note, only: [:show, :edit, :update, :destroy]

  def new
    @personal_note = @school.personal_notes.build
  end

  def create
    @personal_note = @school.personal_notes.build(personal_note_params)
    @personal_note.user = current_user

    if @personal_note.save
      redirect_to school_path(@school), notice: t('personal_notes.created')
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
  end

  def edit
  end

  def update
    if @personal_note.update(personal_note_params)
      redirect_to school_path(@school), notice: t('personal_notes.updated')
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @personal_note.destroy
    redirect_to school_path(@school), notice: t('personal_notes.deleted')
  end

  private

  def set_school
    @school = School.find(params[:school_id])
  end

  def set_personal_note
    @personal_note = @school.personal_notes.find(params[:id])
    
    # If user is not logged in, only allow access to public notes without email whitelist
    unless logged_in?
      unless @personal_note.public? && @personal_note.shared_with_emails.empty?
        redirect_to school_path(@school), alert: t('personal_notes.access_denied')
      end
      return
    end
    
    # If user is logged in, check access based on priority: email whitelist > public > owner
    unless @personal_note.user == current_user || 
           @personal_note.shared_with_emails.include?(current_user.email) ||
           (@personal_note.public? && @personal_note.shared_with_emails.empty?)
      redirect_to school_path(@school), alert: t('personal_notes.access_denied')
    end
  end

  def personal_note_params
    params.require(:personal_note).permit(:title, :text, :public, :email_addresses)
  end
end
