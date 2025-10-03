# Create real schools based on actual Berlin schools
def create_schools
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
      postal_code: "10365",
      district: "Lichtenberg",
      street: "19 Atzpodienstr.",
      city: "Berlin",
      country: "Deutschland",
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
      postal_code: "10247",
      district: "Friedrichshain",
      street: "81-82 Rigaer Straße",
      city: "Berlin",
      country: "Deutschland",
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
      postal_code: "10367",
      district: "Lichtenberg",
      street: "Bornitzstraße",
      city: "Berlin",
      country: "Deutschland",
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
      postal_code: "10243",
      district: "Friedrichshain",
      street: "20-27 Rüdersdorfer Str.",
      city: "Berlin",
      country: "Deutschland",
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
      postal_code: school_data[:postal_code],
      district: school_data[:district],
      street: school_data[:street],
      city: school_data[:city],
      country: school_data[:country],
      school_type: school_type
    )
    
    # Add rich text description if provided
    if school_data[:description]
      school.description = school_data[:description]
      school.save!
    end
    
    puts "Created school: #{school.name} (#{school.latitude}, #{school.longitude}) - #{school.school_type&.name || 'No school type'}"
  end
end
