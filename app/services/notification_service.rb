class NotificationService
  def self.notify_users_of_new_matches
    # Find all unnotified matches
    unnotified_matches = Match.unnotified.includes(:school)
    
    return if unnotified_matches.empty?
    
    # Group matches by school
    matches_by_school = unnotified_matches.group_by(&:school)
    
    matches_by_school.each do |school, matches|
      # Get all subscribed users for this school
      subscribed_users = school.users
      
      next if subscribed_users.empty?
      
      # Send notification to each subscribed user
      subscribed_users.each do |user|
        begin
          UserMailer.new_matches_notification(user, school, matches).deliver_now
          Rails.logger.info "Sent notification to #{user.email} for #{school.name}"
        rescue => e
          Rails.logger.error "Failed to send notification to #{user.email}: #{e.message}"
        end
      end
      
      # Mark matches as notified
      matches.each(&:mark_as_notified!)
    end
    
    Rails.logger.info "Processed #{unnotified_matches.count} matches for #{matches_by_school.keys.count} schools"
  end
  
  def self.send_test_notification(user, school)
    # Create a test match for demonstration
    test_match = Match.new(
      school: school,
      phrase: "Tag der offenen Tür",
      found_at: Time.current,
      url: school.school_website,
      notified: false
    )
    
    UserMailer.new_matches_notification(user, school, [test_match]).deliver_now
  end
end
