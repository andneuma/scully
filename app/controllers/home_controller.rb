class HomeController < ApplicationController
  def index
    @recent_schools = School.limit(5).order(created_at: :desc)
    @recent_matches = Match.includes(:school).recent.limit(10).order(found_at: :desc)
  end
end
