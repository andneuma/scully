class SchoolsController < ApplicationController
  before_action :set_school, only: [:show, :edit, :update, :destroy, :subscribe, :unsubscribe]
  before_action :require_login, except: [:index, :show]

      def index
        @schools = School.includes(:school_types, :demand_statistics)
        
        # Eager load user subscriptions to avoid N+1 queries
        if current_user
          @user_subscriptions = current_user.subscriptions.pluck(:school_id).to_set
        end

        respond_to do |format|
          format.html # Render the index view
              format.json do
                schools_data = @schools.map do |school|
                  {
                    id: school.id,
                    name: school.name,
                    district: school.district,
                    school_types: school.school_type_names.present? ? school.school_type_names.join(', ') : '',
                    address: school.formatted_address_from_components,
                    federal: school.federal,
                    federal_text: school.federal? ? 'Staatlich' : 'Privat',
                    latitude: school.latitude,
                    longitude: school.longitude,
                    students_count: school.students_count,
                    teachers_count: school.teachers_count,
                      demand: school.current_demand&.demand_ratio || nil,
                      open_house_date: school.open_school_date,
                      berlin_school_id: school.berlin_school_id,
                      subscription_status: current_user && @user_subscriptions&.include?(school.id) ? 'subscribed' : nil
                  }
                end

            # Get filter options
            districts = School.distinct.pluck(:district).compact.sort
            school_types = SchoolType.joins(:schools).distinct.pluck(:name).sort

            render json: {
              schools: schools_data,
              filter_options: {
                districts: districts,
                school_types: school_types
              }
            }
          end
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
  
end
