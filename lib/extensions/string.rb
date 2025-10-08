class String
  def is_email?
    # Use URI::MailTo::EMAIL_REGEXP for better email validation
    !!(self =~ URI::MailTo::EMAIL_REGEXP)
  end
end

