class HomeController < ApplicationController
  def index
    @recent_schools = School.limit(3).order(created_at: :desc)
  end
end
