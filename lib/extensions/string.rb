class String
  def is_email?
    # Use URI::MailTo::EMAIL_REGEXP for better email validation
    !!(self =~ URI::MailTo::EMAIL_REGEXP)
  end

  def valid_url?
    # Only allow HTTPS URLs
    return false if blank?
    
    begin
      uri = URI.parse(self)
      uri.is_a?(URI::HTTPS) && !uri.host.nil? && !uri.host.empty?
    rescue URI::InvalidURIError
      false
    end
  end
end

