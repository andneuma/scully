# Create sample comments and replies
def create_comments
  puts "\nCreating sample comments and replies..."

  # Get all users for distribution
  users = User.all
  return if users.empty?

  # Get the first few schools for comments (leave the last one without comments)
  schools_with_comments = School.limit(3)

  schools_with_comments.each_with_index do |school, index|
    # Create 1-3 comments per school
    comment_count = [1, 2, 3].sample
    
    comment_count.times do |comment_idx|
      # Distribute users across comments - use different users for variety
      comment_user = users.sample
      
      comment = school.comments.create!(
        user: comment_user,
        title: [
          "Tolle Schule!",
          "Sehr empfehlenswert",
          "Gute Erfahrungen gemacht",
          "Interessante pädagogische Konzepte",
          "Freundliche Atmosphäre",
          "Moderne Ausstattung"
        ].sample,
        content: [
          "Mein Kind geht hier zur Schule und wir sind sehr zufrieden. Die Lehrer sind engagiert und die Atmosphäre ist sehr positiv.",
          "Kann diese Schule nur empfehlen! Das pädagogische Konzept überzeugt und die Kinder fühlen sich wohl.",
          "Sehr gute Betreuung und individuelle Förderung. Die Kommunikation mit den Lehrern funktioniert ausgezeichnet.",
          "Die Schule hat ein interessantes Konzept und die Kinder lernen gerne hier. Kann ich weiterempfehlen.",
          "Moderne Ausstattung und engagierte Lehrer. Mein Kind ist sehr gerne hier und hat sich gut entwickelt.",
          "Positive Erfahrungen mit der Schule. Die Atmosphäre ist freundlich und die Kinder werden gut gefördert."
        ].sample
      )
      
      # Add 1-2 replies to some comments (not all)
      if comment_idx < 2 && [true, false].sample
        reply_count = [1, 2].sample
        
        reply_count.times do |reply_idx|
          # Use a different user for replies (not the comment author)
          reply_user = users.reject { |u| u == comment_user }.sample
          
          Comment.create!(
            school: school,
            user: reply_user,
            parent: comment,
            title: "Re: #{comment.title}",
            content: [
              "Stimme zu! Wir haben ähnliche Erfahrungen gemacht.",
              "Kann ich bestätigen. Sehr zufrieden mit der Schule.",
              "Danke für den Tipp! Werde mir die Schule mal anschauen.",
              "Interessant zu hören. Wie ist denn die Betreuung am Nachmittag?",
              "Wir überlegen auch, unser Kind dort anzumelden. Wie sind die Anmeldezeiten?",
              "Gute Frage! Die Schule hat ein sehr durchdachtes Konzept."
            ].sample
          )
        end
      end
    end
    
    puts "Created #{comment_count} comments for #{school.name}"
  end
end
