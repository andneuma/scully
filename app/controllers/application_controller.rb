class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  before_action :current_user
  before_action :set_locale

  private

  def set_locale
    I18n.locale = session[:locale] || I18n.default_locale
  end

  def current_user
    @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
  end

  def logged_in?
    !!current_user
  end

  def require_login
    puts "require_login called - logged_in?: #{logged_in?}, current_user: #{current_user.inspect}"
    unless logged_in?
      flash[:alert] = "You must be logged in to access this page."
      puts "Redirecting to login_path: #{login_path}"
      redirect_to login_path
    end
  end

  helper_method :current_user, :logged_in?
end
