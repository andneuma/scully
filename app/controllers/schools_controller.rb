class SchoolsController < ApplicationController
  before_action :set_school, only: [:show, :edit, :update, :destroy, :subscribe, :unsubscribe]
  before_action :require_login, except: [:index, :show]

  def index
    @schools = School.all
  end

  def show
    @recent_matches = @school.recent_matches
  end

  def new
    @school = School.new
    @school_types = SchoolType.by_name
  end

  def create
    @school = School.new(school_params)
    @school_types = SchoolType.by_name
    
    if @school.save
      redirect_to @school, notice: 'School was successfully created.'
    else
      render :new
    end
  end

  def edit
    @school_types = SchoolType.by_name
  end

  def update
    if @school.update(school_params)
      redirect_to @school, notice: 'School was successfully updated.'
    else
      render :edit
    end
  end

  def destroy
    @school.destroy
    redirect_to schools_url, notice: 'School was successfully deleted.'
  end

  def subscribe
    if logged_in?
      current_user.subscribe_to(@school)
      redirect_to schools_path, notice: 'Successfully subscribed to notifications for this school.'
    else
      redirect_to login_path, alert: 'Please log in to subscribe to notifications.'
    end
  end

  def unsubscribe
    if logged_in?
      current_user.unsubscribe_from(@school)
      redirect_to schools_path, notice: 'Successfully unsubscribed from notifications for this school.'
    else
      redirect_to login_path
    end
  end

  private

  def set_school
    @school = School.find(params[:id])
  end

  def school_params
    params.require(:school).permit(:name, :address, :website, :tag_names, :school_type_id, :open_school_date, :website_dates)
  end
end
