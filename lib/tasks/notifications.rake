namespace :notifications do
  desc "Send notifications for new matches to subscribed users"
  task send_new_matches: :environment do
    puts "Checking for new matches to notify users about..."
    
    unnotified_count = Match.unnotified.count
    
    if unnotified_count > 0
      puts "Found #{unnotified_count} unnotified matches. Sending notifications..."
      NotificationService.notify_users_of_new_matches
      puts "Notifications sent successfully!"
    else
      puts "No new matches to notify about."
    end
  end

  desc "Send a test notification to a user for a school"
  task :test_notification, [:user_id, :school_id] => :environment do |t, args|
    user_id = args[:user_id]
    school_id = args[:school_id]
    
    if user_id.blank? || school_id.blank?
      puts "Usage: rails notifications:test_notification[USER_ID,SCHOOL_ID]"
      exit 1
    end
    
    user = User.find_by(id: user_id)
    school = School.find_by(id: school_id)
    
    unless user && school
      puts "User or school not found"
      exit 1
    end
    
    puts "Sending test notification to #{user.email} for #{school.name}..."
    
    begin
      NotificationService.send_test_notification(user, school)
      puts "✓ Test notification sent successfully!"
    rescue => e
      puts "✗ Failed to send test notification: #{e.message}"
    end
  end
end
