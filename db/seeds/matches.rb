# Create some sample matches
def create_matches
  sample_matches = [
    {
      school: School.first,
      phrase: "Tag der offenen Tür",
      found_at: 2.days.ago,
      url: School.first&.website,
      notified: true
    },
    {
      school: School.second,
      phrase: "Informationstag",
      found_at: 1.day.ago,
      url: School.second&.website,
      notified: false
    }
  ]

  sample_matches.each do |match_data|
    if match_data[:school]
      match = Match.create!(match_data)
      puts "Created match: #{match.phrase} for #{match.school.name}"
    end
  end
end
