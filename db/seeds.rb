# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Create sample schools
schools_data = [
  {
    name: "Gymnasium Musterstadt",
    address: "Musterstraße 123\n12345 Musterstadt",
    website: "https://www.gymnasium-musterstadt.de",
    open_school_date: "2025-09-01",
    website_dates: "Tag der offenen Tür: 15. März 2025\nInformationstag: 20. März 2025\nAnmeldung: 1. April - 15. April 2025"
  },
  {
    name: "Realschule Beispielort",
    address: "Beispielweg 456\n54321 Beispielort",
    website: "https://www.realschule-beispielort.de",
    open_school_date: "2025-08-15",
    website_dates: "Schnuppertag: 10. Februar 2025\nElterninfo: 12. Februar 2025\nBesichtigung: 14. Februar 2025"
  },
  {
    name: "Grundschule Testdorf",
    address: "Testplatz 789\n98765 Testdorf",
    website: "https://www.grundschule-testdorf.de",
    open_school_date: nil,
    website_dates: nil
  }
]

schools_data.each do |school_data|
  school = School.find_or_create_by!(name: school_data[:name]) do |s|
    s.address = school_data[:address]
    s.website = school_data[:website]
    s.open_school_date = school_data[:open_school_date]
    s.website_dates = school_data[:website_dates]
  end
  
  # Update existing schools with new fields if they don't have them
  if school.open_school_date.blank? && school_data[:open_school_date].present?
    school.update!(open_school_date: school_data[:open_school_date])
  end
  if school.website_dates.blank? && school_data[:website_dates].present?
    school.update!(website_dates: school_data[:website_dates])
  end
  
  puts "Created/found school: #{school.name}"
end

# Create a sample user
sample_user = User.find_or_create_by!(email: "test@example.com") do |u|
  u.name = "Test User"
  u.password = "password123"
  u.password_confirmation = "password123"
end
puts "Created/found user: #{sample_user.email}"

# Create default user
default_user = User.find_or_create_by!(email: "user@test.com") do |u|
  u.name = "Default User"
  u.password = "secret123"
  u.password_confirmation = "secret123"
end
puts "Created/found default user: #{default_user.email}"

# Subscribe the user to the first school
first_school = School.first
if first_school && !sample_user.subscribed_to?(first_school)
  sample_user.subscribe_to(first_school)
  puts "Subscribed #{sample_user.email} to #{first_school.name}"
end

# Create some sample matches
if Match.count == 0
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

# Create default school types
school_types = [
  { name: "Grundschule (staatlich)", text: "State primary school covering grades 1-4", federal: false },
  { name: "freie Grundschule", text: "Private primary school covering grades 1-4", federal: false },
  { name: "freie Schule mit Oberstufe", text: "Private school with upper secondary level", federal: false },
  { name: "Gymnasium", text: "Academic secondary school leading to Abitur", federal: false },
  { name: "Integrierte Sekundarstufe (ISS)", text: "Integrated secondary school combining different tracks", federal: false },
  { name: "Gemeinschaftsschule", text: "Community school with mixed-age learning", federal: false },
  { name: "Berufliches Gymnasium/Oberstufenzentrum (OSZ)", text: "Vocational upper secondary school", federal: false },
  { name: "Sonderpädagogische Schule", text: "Special needs school for students with disabilities", federal: false }
]

school_types.each do |type_attrs|
  school_type = SchoolType.find_or_create_by(name: type_attrs[:name]) do |st|
    st.text = type_attrs[:text]
    st.federal = type_attrs[:federal]
  end
  puts "Created/found school type: #{school_type.name}"
end

puts "\nSeed data created successfully!"
puts "Sample login: test@example.com / password123"
puts "Default login: user@test.com / secret123"
