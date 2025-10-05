class SchoolsController < ApplicationController
  before_action :set_school, only: [:show, :edit, :update, :destroy, :subscribe, :unsubscribe]
  before_action :require_login, except: [:index, :show]

  def index
    # Get ALL schools for Stimulus (client-side filtering)
    all_schools = School.includes(:school_type, :subscriptions, :demand_statistics)
    
    # Apply server-side filters for initial display
    @schools = all_schools
    
    if params[:search].present?
      @schools = @schools.where("name ILIKE ?", "%#{params[:search]}%")
    end
    
    # Handle school type filtering (school_type_X parameters)
    school_type_ids = []
    params.each do |key, value|
      if key.start_with?('school_type_') && value == '1'
        school_type_id = key.gsub('school_type_', '').to_i
        school_type_ids << school_type_id if school_type_id > 0
      end
    end
    
    if school_type_ids.any?
      @schools = @schools.where(school_type_id: school_type_ids)
    end
    
    # Handle district filtering
    district_filters = []
    params.each do |key, value|
      if key.start_with?('district_') && value == '1'
        district_name = key.gsub('district_', '').humanize
        district_filters << district_name
      end
    end
    
    if district_filters.any?
      @schools = @schools.where(district: district_filters)
    end
    
    # Handle federal status filtering
    federal_filters = []
    if params[:federal_state] == '1'
      federal_filters << true
    end
    if params[:federal_private] == '1'
      federal_filters << false
    end
    
    unless federal_filters.empty?
      @schools = @schools.where(federal: federal_filters)
    end
    
    if params[:subscribed_only] == "1" && logged_in?
      @schools = @schools.joins(:subscriptions).where(subscriptions: { user_id: current_user.id })
    end
    
    # Apply sorting
    case params[:sort]
    when 'name_asc'
      @schools = @schools.order(:name)
    when 'name_desc'
      @schools = @schools.order(name: :desc)
    when 'date_asc'
      @schools = @schools.order(:open_school_date)
    when 'date_desc'
      @schools = @schools.order(open_school_date: :desc)
    when 'created_desc'
      @schools = @schools.order(created_at: :desc)
    when 'created_asc'
      @schools = @schools.order(:created_at)
    else
      # Default sorting
      @schools = @schools.order(:name)
    end
    
    # Pass slim school data to Stimulus for client-side filtering
    @schools_data = all_schools.map do |school|
      data = school.as_json(
        only: [:id, :name, :federal, :latitude, :longitude, :students_count, :open_school_date, :district, :school_type_id, :address, :telephone, :email, :website, :street, :postal_code, :city],
        include: { 
          school_type: { only: [:id, :name], methods: [:color, :text_color] },
          subscriptions: { only: [:user_id] }
        },
        methods: [:display_students_count, :display_teachers_count, :student_teacher_ratio, :display_district, :display_school_type]
      )
      # Add available degrees abbreviations
      data['available_degrees'] = school.available_degrees.map(&:abbreviation)
      
      # Add demand statistics if available
      data['has_demand_data'] = school.has_demand_data?
      if school.has_demand_data?
        demand = school.current_demand
        data['current_demand'] = {
          demand_ratio: demand.demand_ratio,
          first_choices: demand.first_choices,
          available_spots: demand.available_spots,
          oversubscribed: demand.oversubscribed?
        }
      end
      
      data
    end
    @current_user_data = current_user&.as_json
  end

  def my_schools
    # Only show subscribed schools for the current user
    @schools = current_user.schools
    
    # Filter by search term if provided
    if params[:search].present?
      @schools = @schools.where("name ILIKE ?", "%#{params[:search]}%")
    end
    
    # Filter by school type if provided
    if params[:school_type_id].present?
      @schools = @schools.where(school_type_id: params[:school_type_id])
    end
    
    # Apply sorting
    case params[:sort]
    when 'name_asc'
      @schools = @schools.order(:name)
    when 'name_desc'
      @schools = @schools.order(name: :desc)
    when 'date_asc'
      @schools = @schools.order(:open_school_date)
    when 'date_desc'
      @schools = @schools.order(open_school_date: :desc)
    when 'created_desc'
      @schools = @schools.order(created_at: :desc)
    when 'created_asc'
      @schools = @schools.order(:created_at)
    else
      # Default sorting
      @schools = @schools.order(:name)
    end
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
    current_user.subscribe_to(@school)
    redirect_to @school, notice: 'Successfully subscribed to notifications for this school.'
  end

  def unsubscribe
    current_user.unsubscribe_from(@school)
    redirect_to @school, notice: 'Successfully unsubscribed from notifications for this school.'
  end

  private

  def set_school
    @school = School.find(params[:id])
  end

  def school_params
    params.require(:school).permit(:name, :address, :website, :telephone, :email, :tag_names, :school_type_id, :open_school_date, :website_dates, :self_portrait, :information)
  end
end
