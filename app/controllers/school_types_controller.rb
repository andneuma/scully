class SchoolTypesController < ApplicationController
  before_action :set_school_type, only: [:show, :edit, :update, :destroy]
  before_action :require_login, except: [:index, :show]

  def index
    @school_types = SchoolType.by_name
  end

  def show
  end

  def new
    @school_type = SchoolType.new
  end

  def create
    @school_type = SchoolType.new(school_type_params)
    
    if @school_type.save
      redirect_to @school_type, notice: 'School type was successfully created.'
    else
      render :new
    end
  end

  def edit
  end

  def update
    if @school_type.update(school_type_params)
      redirect_to @school_type, notice: 'School type was successfully updated.'
    else
      render :edit
    end
  end

  def destroy
    begin
      @school_type.destroy
      redirect_to school_types_url, notice: 'School type was successfully deleted.'
    rescue ActiveRecord::DeleteRestrictionError
      redirect_to school_types_url, alert: 'Cannot delete school type that is assigned to schools.'
    end
  end

  private

  def set_school_type
    @school_type = SchoolType.find(params[:id])
  end

  def school_type_params
    params.require(:school_type).permit(:name, :text, :federal)
  end
end
