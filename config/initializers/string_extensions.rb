# String extensions
class String
  def valid_url?
    return false if blank?
    
    uri = URI.parse(self)
    # Must be HTTPS and have a host
    uri.is_a?(URI::HTTPS) && !uri.host.nil? && !uri.host.empty?
  rescue URI::InvalidURIError
    false
  end
end
