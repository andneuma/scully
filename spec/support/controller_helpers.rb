module ControllerHelpers
  def login_user(user)
    if respond_to?(:session)
      session[:user_id] = user.id
    elsif respond_to?(:visit)
      # For feature specs, we need to visit the login page and fill the form
      visit login_path
      fill_in 'Email', with: user.email
      fill_in 'Password', with: 'password123'
      click_button 'Log In'
    else
      # For request specs, we need to set the session in the request
      allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(user)
    end
  end

  def logout_user
    if respond_to?(:session)
      session[:user_id] = nil
    elsif respond_to?(:visit)
      visit logout_path
    else
      allow_any_instance_of(ApplicationController).to receive(:current_user).and_return(nil)
    end
  end
end

RSpec.configure do |config|
  config.include ControllerHelpers, type: :controller
  config.include ControllerHelpers, type: :request
  config.include ControllerHelpers, type: :feature
end


