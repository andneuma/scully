class LocalesController < ApplicationController
  def update
    locale = params[:locale]
    
    if I18n.available_locales.include?(locale.to_sym)
      I18n.locale = locale.to_sym
      session[:locale] = locale
      redirect_back(fallback_location: root_path)
    else
      redirect_back(fallback_location: root_path, alert: t('messages.invalid_language'))
    end
  end
end
