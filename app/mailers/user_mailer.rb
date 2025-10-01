class UserMailer < ApplicationMailer
  default from: 'noreply@schoolopenhouse.com'

  def new_matches_notification(user, school, matches)
    @user = user
    @school = school
    @matches = matches
    
    mail(
      to: @user.email,
      subject: "New Open House Events Found at #{@school.name}"
    )
  end
end
