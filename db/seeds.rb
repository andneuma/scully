# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).

# Clear existing data for fresh seeding
puts "Clearing existing data..."
Match.destroy_all
Subscription.destroy_all
School.destroy_all
User.destroy_all
SchoolType.destroy_all
Tag.destroy_all
SchoolTag.destroy_all

puts "Creating fresh seed data..."

# Create default school types first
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
  school_type = SchoolType.create!(
    name: type_attrs[:name],
    text: type_attrs[:text],
    federal: type_attrs[:federal]
  )
  puts "Created school type: #{school_type.name}"
end

# Create real schools based on actual Berlin schools
schools_data = [
  {
    name: "Schule auf dem lichten Berg",
    address: "Atzpodienstr. 19, 10365 Berlin",
    website: "https://www.gs-lichtenberg-berlin.de/",
    telephone: "+49 30 5779 1234",
    email: "sekretariat@gs-lichtenberg-berlin.de",
    open_school_date: nil,
    website_dates: "https://www.gs-lichtenberg-berlin.de/termine/",
    latitude: 52.516927,
    longitude: 13.495034,
    school_type: "Grundschule (staatlich)",
    description: "<h3>Über unsere Schule</h3><p>Die <strong>Schule auf dem lichten Berg</strong> ist eine staatliche Grundschule im Herzen von Lichtenberg. Wir bieten eine <em>ganztägige Betreuung</em> und fördern die individuellen Stärken unserer Schülerinnen und Schüler.</p><h4>Unsere Schwerpunkte:</h4><ul><li>Musikalische Früherziehung</li><li>Sport und Bewegung</li><li>Naturwissenschaftliche Experimente</li><li>Soziales Lernen</li></ul><p>Besuchen Sie uns am <strong>Tag der offenen Tür</strong> und lernen Sie unsere moderne Ausstattung und engagierten Lehrkräfte kennen!</p>"
  },
  {
    name: "Heinrich-Hertz-Gymnasium",
    address: "Rigaer Straße 81-82, 10247 Berlin",
    website: "https://hhgym.de/",
    telephone: "+49 30 2936 5678",
    email: "info@hhgym.de",
    open_school_date: nil,
    website_dates: "https://hhgym.de/category/aus-der-schulleitung/",
    latitude: 52.517233,
    longitude: 13.462967,
    school_type: "Gymnasium",
    description: "<h3>Willkommen am Heinrich-Hertz-Gymnasium</h3><p>Das <strong>Heinrich-Hertz-Gymnasium</strong> ist ein traditionsreiches Gymnasium in Friedrichshain mit einem modernen pädagogischen Konzept. Wir bereiten unsere Schülerinnen und Schüler optimal auf das <em>Abitur</em> vor.</p><h4>Besondere Angebote:</h4><ul><li>MINT-Schwerpunkt (Mathematik, Informatik, Naturwissenschaften, Technik)</li><li>Bilingualer Unterricht in Englisch</li><li>Musikklassen und Orchester</li><li>Sportprofil mit modernen Sportanlagen</li><li>Studien- und Berufsorientierung</li></ul><p>Unser engagiertes Kollegium fördert sowohl die <strong>akademische Exzellenz</strong> als auch die persönliche Entwicklung unserer Schülerinnen und Schüler.</p>"
  },
  {
    name: "Grundschule am Campus Hedwig",
    address: "Bornitzstraße, 10367 Berlin",
    website: "https://sozdia.de/taetigkeitsbereiche/schule/grundschule-am-campus-hedwig/ueber-uns",
    telephone: "+49 30 1234 9012",
    email: "kontakt@campus-hedwig.de",
    open_school_date: nil,
    website_dates: "https://sozdia.de/taetigkeitsbereiche/schule/grundschule-am-campus-hedwig/termine",
    latitude: 52.549039,
    longitude: 13.495277,
    school_type: "freie Grundschule",
    description: "<h3>Grundschule am Campus Hedwig</h3><p>Unsere <strong>freie Grundschule</strong> ist Teil des Campus Hedwig und bietet eine innovative Lernumgebung für Grundschülerinnen und -schüler. Als private Schule legen wir besonderen Wert auf <em>individuelle Förderung</em> und ganzheitliche Bildung.</p><h4>Unser pädagogisches Konzept:</h4><ul><li>Jahrgangsübergreifendes Lernen</li><li>Projektorientierter Unterricht</li><li>Digitale Medienkompetenz</li><li>Gewaltfreie Kommunikation</li><li>Umweltbildung und Nachhaltigkeit</li><li>Alternative Lernmethoden und freie Entfaltung</li></ul><p>Der Campus Hedwig bietet eine <strong>einzigartige Lernatmosphäre</strong> mit modernen Räumen und einem engagierten Team aus Lehrkräften und pädagogischen Fachkräften.</p>"
  },
  {
    name: "Ellen-Key-Schule",
    address: "Rüdersdorfer Str. 20-27, 10243 Berlin",
    website: "https://ellen-key-schule.de/",
    telephone: "+49 30 3456 7890",
    email: "info@ellen-key-schule.de",
    open_school_date: nil,
    website_dates: "https://ellen-key-schule.de/tag-der-offenen-tur/",
    latitude: 52.517389,
    longitude: 13.395131,
    school_type: "Integrierte Sekundarstufe (ISS)",
    description: "<h3>Die Ellen-Key-Schule</h3><p>Die <strong>Ellen-Key-Schule</strong> ist eine lebendige Integrierte Sekundarschule in Friedrichshain, die nach der schwedischen Pädagogin Ellen Key benannt ist. Wir schaffen eine <em>liebevolle und fördernde</em> Lernumgebung für alle Jugendlichen.</p><h4>Unsere Besonderheiten:</h4><ul><li>Montessori-inspirierte Pädagogik</li><li>Kreative Werkstätten und Ateliers</li><li>Garten und Naturerfahrung</li><li>Inklusive Bildung für alle</li><li>Elternpartizipation und Gemeinschaft</li><li>Ganztagsbetreuung und individuelle Förderung</li></ul><p>Wir fördern die <strong>Selbstständigkeit</strong> und das <strong>soziale Miteinander</strong> unserer Schülerinnen und Schüler in einer offenen und wertschätzenden Atmosphäre.</p>"
  }
]

schools_data.each do |school_data|
  # Find the school type
  school_type = SchoolType.find_by(name: school_data[:school_type])
  
  school = School.create!(
    name: school_data[:name],
    address: school_data[:address],
    website: school_data[:website],
    telephone: school_data[:telephone],
    email: school_data[:email],
    open_school_date: school_data[:open_school_date],
    website_dates: school_data[:website_dates],
    latitude: school_data[:latitude],
    longitude: school_data[:longitude],
    school_type: school_type
  )
  
  # Add rich text description if provided
  if school_data[:description]
    school.description = school_data[:description]
    school.save!
  end
  
  puts "Created school: #{school.name} (#{school.latitude}, #{school.longitude}) - #{school.school_type&.name || 'No school type'}"
end

# Create sample users
sample_user = User.create!(
  email: "test@example.com",
  name: "Test User",
  password: "password123",
  password_confirmation: "password123"
)
puts "Created user: #{sample_user.email}"

default_user = User.create!(
  email: "user@test.com",
  name: "Default User",
  password: "secret123",
  password_confirmation: "secret123"
)
puts "Created user: #{default_user.email}"

# Subscribe the user to the first school
first_school = School.first
if first_school && !sample_user.subscribed_to?(first_school)
  sample_user.subscribe_to(first_school)
  puts "Subscribed #{sample_user.email} to #{first_school.name}"
end

# Create some sample matches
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


puts "\nSeed data created successfully!"
puts "Sample login: test@example.com / password123"
puts "Default login: user@test.com / secret123"
