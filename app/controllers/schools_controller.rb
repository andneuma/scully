class SchoolsController < ApplicationController
  before_action :set_school, only: [:show, :edit, :update, :destroy, :subscribe, :unsubscribe]
  before_action :require_login, except: [:index, :show]

  def index
    # Initialize or update session filters
    if params[:clear_filters] == '1'
      # Clear all filters from session
      session[:school_filters] = {}
      redirect_to schools_path and return
    end
    
    # Start with session filters or empty hash
    @filters = session[:school_filters] || {}
    
    # Merge incoming URL parameters (only if explicitly provided)
    incoming_filters = extract_filter_params
    @filters.merge!(incoming_filters) if incoming_filters.any?
    
    # Clean up empty values
    @filters.reject! { |k, v| v.blank? || (v.is_a?(Array) && v.empty?) }
    
    # Save filters back to session
    session[:school_filters] = @filters
    
    # Handle column visibility from URL parameters or session
    if params[:columns].present?
      # Convert array to hash with all columns
      visible_columns = params[:columns]
      session[:column_visibility] = {
        'name' => visible_columns.include?('name'),
        'district' => visible_columns.include?('district'),
        'type' => visible_columns.include?('type'),
        'federal' => visible_columns.include?('federal'),
        'students' => visible_columns.include?('students'),
        'teachers' => visible_columns.include?('teachers'),
        'demand' => visible_columns.include?('demand'),
        'open_house_date' => visible_columns.include?('open_house_date')
      }
    end
    @column_visibility = session[:column_visibility] || {
      'name' => true,
      'district' => true, 
      'type' => true,
      'federal' => false,
      'students' => false,
      'teachers' => false,
      'demand' => false,
      'open_house_date' => false
    }
    
    # Handle filter bar visibility from URL parameters or session
    if params[:filter_hidden].present?
      session[:filter_hidden] = params[:filter_hidden] == 'true'
    end
    @filter_hidden = session[:filter_hidden] || false
    
    # Apply server-side filters from session
    @schools = School.includes(:school_types, :subscriptions, :demand_statistics, :tags, school_types: :degrees)
    
    # Preload user's subscribed school IDs for efficient checking
    if logged_in?
      @subscribed_school_ids = current_user.subscriptions.pluck(:school_id).to_set
    end
    
    # Search filter
    if @filters[:search].present?
      @schools = @schools.where("name ILIKE ?", "%#{@filters[:search]}%")
    end
    
    # School type filter (array of IDs) - include schools that have ANY of the selected types
    if @filters[:school_types].present?
      @schools = @schools.where(
        id: SchoolSchoolType.where(school_type_id: @filters[:school_types]).select(:school_id)
      )
    end
    
    # District filter (array of names)
    if @filters[:districts].present?
      @schools = @schools.where(district: @filters[:districts])
    end
    
    # Federal status filter (array of booleans)
    if @filters[:federal].present?
      if @filters[:federal].include?('state') && @filters[:federal].include?('private')
        # Both selected - show all schools (no filter)
        # Do nothing
      elsif @filters[:federal].include?('state')
        # Only state selected - show federal schools
        @schools = @schools.where(federal: true)
      elsif @filters[:federal].include?('private')
        # Only private selected - show non-federal schools
        @schools = @schools.where(federal: false)
      end
    end
    
    # Subscribed only filter
    if @filters[:subscribed_only] == true && logged_in?
      @schools = @schools.joins(:subscriptions).where(subscriptions: { user_id: current_user.id })
    end
    
    # Apply sorting
    case @filters[:sort]
    when 'name_asc'
      @schools = @schools.order(:name)
    when 'name_desc'
      @schools = @schools.order(name: :desc)
    when 'district_asc'
      @schools = @schools.order(:district)
    when 'district_desc'
      @schools = @schools.order(district: :desc)
    when 'type_asc'
      @schools = @schools.joins(:school_types).order('school_types.name')
    when 'type_desc'
      @schools = @schools.joins(:school_types).order('school_types.name DESC')
    when 'demand_asc'
      @schools = @schools.left_joins(:demand_statistics)
        .order(Arel.sql('COALESCE((demand_statistics.first_choices::float / NULLIF(demand_statistics.available_spots, 0)) * 100, 0) ASC'))
    when 'demand_desc'
      @schools = @schools.left_joins(:demand_statistics)
        .order(Arel.sql('COALESCE((demand_statistics.first_choices::float / NULLIF(demand_statistics.available_spots, 0)) * 100, 0) DESC'))
    when 'federal_asc'
      @schools = @schools.order(:federal)
    when 'federal_desc'
      @schools = @schools.order(federal: :desc)
    when 'students_asc'
      @schools = @schools.order(:students_count)
    when 'students_desc'
      @schools = @schools.order(students_count: :desc)
    when 'teachers_asc'
      @schools = @schools.order(:teachers_count)
    when 'teachers_desc'
      @schools = @schools.order(teachers_count: :desc)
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
    
    # Respond to different formats
    respond_to do |format|
      format.html # Render the normal HTML view
      format.json { render json: schools_for_map(@schools) }
    end
  end

  def my_schools
    # Only show subscribed schools for the current user
    @schools = current_user.schools
    
    # Filter by search term if provided
    if params[:search].present?
      @schools = @schools.where("name ILIKE ?", "%#{params[:search]}%")
    end
    
    # Filter by school type if provided - include schools that have this type (even if they have others)
    if params[:school_type_id].present?
      @schools = @schools.where(
        id: SchoolSchoolType.where(school_type_id: params[:school_type_id]).select(:school_id)
      )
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
    @personal_notes = @school.personal_notes.visible_to_user(current_user).order(created_at: :desc)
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
      @school_types = SchoolType.by_name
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
    permitted_params = params.require(:school).permit(
      :name, :address, :school_website, :telephone, :email, :tag_names, 
      { school_type_ids: [] }, :open_school_date, :school_websites_open_school, 
      :school_websites_sources, :self_portrait, :information
    )
    
    # Process school_websites_open_school to split by comma, semicolon, or newline
    if permitted_params[:school_websites_open_school].present?
      urls = permitted_params[:school_websites_open_school]
        .split(/[,;\n]/)
        .map(&:strip)
        .reject(&:blank?)
      permitted_params[:school_websites_open_school] = urls
    else
      permitted_params[:school_websites_open_school] = []
    end
    
    permitted_params
  end
  
  def extract_filter_params
    filters = {}
    
    # Search
    filters[:search] = params[:search] if params[:search].present?
    
    # School types (array parameter)
    if params[:school_types].present?
      filters[:school_types] = Array(params[:school_types]).map(&:to_i).reject(&:zero?)
    end
    
    # Districts (array parameter)
    if params[:districts].present?
      filters[:districts] = Array(params[:districts])
    end
    
    # Federal status (array parameter)
    if params[:federal].present?
      filters[:federal] = Array(params[:federal])
    end
    
    # Subscribed only (boolean)
    if params[:subscribed_only].present?
      filters[:subscribed_only] = params[:subscribed_only] == '1'
    end
    
    # Sorting
    filters[:sort] = params[:sort] if params[:sort].present?
    
    filters
  end
  
  # Helper method to format schools data for map
  def schools_for_map(schools)
    schools.map do |school|
      current_demand = school.current_demand
      {
        id: school.id,
        name: school.name,
        latitude: school.latitude,
        longitude: school.longitude,
        school_types: school.school_type_names,
        school_type_colors: school.school_types.map(&:color),
        district: school.district,
        federal: school.federal,
        address: school.address,
        url: Rails.application.routes.url_helpers.school_path(school),
        demand_percentage: current_demand&.demand_ratio,
        available_spots: current_demand&.available_spots,
        first_choices: current_demand&.first_choices
      }
    end
  end
end
