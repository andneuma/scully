# Import real schools using Capybara scraper
def create_schools
  puts "🌍 Importing 10 random schools using Capybara scraper..."
  puts "=" * 60
  
  begin
    # Initialize the importer with Capybara enabled for full stats
    importer = Importers::BerlinSchools::Importer.new(
      random_mode: true,
      random_count: 10,
      use_capybara: true
    )
    
    # Run the import
    importer.import
    
    puts "\n✅ School import completed successfully!"
    puts "📊 Statistics are displayed above."
    
    # Now import demand statistics
    puts "\n📈 Importing demand statistics..."
    puts "=" * 60
    
    begin
      demand_scraper = Importers::DemandStatistics::Scraper.new
      demand_stats = demand_scraper.scrape_all
      
      puts "\n✅ Demand statistics import completed!"
      puts "📊 Demand Statistics:"
      puts "  - Schools processed: #{demand_stats[:total_processed]}"
      puts "  - Schools matched: #{demand_stats[:schools_matched]}"
      puts "  - Schools not found: #{demand_stats[:schools_not_found]}"
      puts "  - Records created: #{demand_stats[:records_created]}"
      puts "  - Records updated: #{demand_stats[:records_updated]}"
      puts "  - Errors: #{demand_stats[:errors]}"
      
      if demand_stats[:errors] > 0
        puts "\n⚠️  Some errors occurred during demand import:"
        demand_stats[:error_messages].each { |error| puts "  - #{error}" }
      end
      
    rescue => e
      puts "❌ Error during demand statistics import: #{e.message}"
      puts "Continuing without demand statistics..."
    end
    
  rescue => e
    puts "❌ Error during import: #{e.message}"
    puts "Falling back to static test data..."
    
    # Fallback to static data if import fails
    create_fallback_schools
  end
end

# Fallback method with static test data
def create_fallback_schools
  puts "Creating fallback test schools..."
  
  schools_data = [
    {
      name: "Test-Schule 1",
      address: "Atzpodienstr. 19, 10365 Berlin",
      school_website: "https://www.gs-lichtenberg-berlin.de/",
      telephone: "+49 30 5779 1234",
      email: "sekretariat@gs-lichtenberg-berlin.de",
      open_school_date: nil,
      school_websites_open_school: ["https://www.gs-lichtenberg-berlin.de/termine/"],
      latitude: 52.516927,
      longitude: 13.495034,
      postal_code: "10365",
      district: "Lichtenberg",
      street: "19 Atzpodienstr.",
      city: "Berlin",
      country: "Deutschland",
      school_type: "Grundschule (staatlich)",
      federal: true,
      self_portrait: "<h3>Über unsere Schule</h3><p>Die <strong>Test-Schule 1</strong> ist eine staatliche Grundschule im Herzen von Lichtenberg. Wir bieten eine <em>ganztägige Betreuung</em> und fördern die individuellen Stärken unserer Schülerinnen und Schüler.</p><h4>Unsere Schwerpunkte:</h4><ul><li>Musikalische Früherziehung</li><li>Sport und Bewegung</li><li>Naturwissenschaftliche Experimente</li><li>Soziales Lernen</li></ul><p>Besuchen Sie uns am <strong>Tag der offenen Tür</strong> und lernen Sie unsere moderne Ausstattung und engagierten Lehrkräfte kennen!</p>",
      information: ""
    },
    {
      name: "Test-Schule 2",
      address: "Rigaer Straße 81-82, 10247 Berlin",
      school_website: "https://hhgym.de/",
      telephone: "+49 30 2936 5678",
      email: "info@hhgym.de",
      open_school_date: nil,
      school_websites_open_school: ["https://hhgym.de/category/aus-der-schulleitung/"],
      latitude: 52.517233,
      longitude: 13.462967,
      postal_code: "10247",
      district: "Friedrichshain",
      street: "81-82 Rigaer Straße",
      city: "Berlin",
      country: "Deutschland",
      school_type: "Gymnasium",
      federal: true,
      self_portrait: "<h3>Willkommen an der Test-Schule 2</h3><p>Die <strong>Test-Schule 2</strong> ist ein traditionsreiches Gymnasium in Friedrichshain mit einem modernen pädagogischen Konzept. Wir bereiten unsere Schülerinnen und Schüler optimal auf das <em>Abitur</em> vor.</p><h4>Besondere Angebote:</h4><ul><li>MINT-Schwerpunkt (Mathematik, Informatik, Naturwissenschaften, Technik)</li><li>Bilingualer Unterricht in Englisch</li><li>Musikklassen und Orchester</li><li>Sportprofil mit modernen Sportanlagen</li><li>Studien- und Berufsorientierung</li></ul><p>Unser engagiertes Kollegium fördert sowohl die <strong>akademische Exzellenz</strong> als auch die persönliche Entwicklung unserer Schülerinnen und Schüler.</p>",
      information: ""
    }
  ]

  schools_data.each do |school_data|
    # Find the school type
    school_type = SchoolType.find_by(name: school_data[:school_type])
    
    school = School.create!(
      name: school_data[:name],
      address: school_data[:address],
      school_website: school_data[:school_website],
      telephone: school_data[:telephone],
      email: school_data[:email],
      open_school_date: school_data[:open_school_date],
      school_websites_open_school: school_data[:school_websites_open_school] || [],
      latitude: school_data[:latitude],
      longitude: school_data[:longitude],
      postal_code: school_data[:postal_code],
      district: school_data[:district],
      street: school_data[:street],
      city: school_data[:city],
      country: school_data[:country],
      school_type: school_type,
      federal: school_data[:federal]
    )
    
    # Add rich text fields if provided
    if school_data[:self_portrait]
      school.self_portrait = school_data[:self_portrait]
      school.save!
    end
    
    if school_data[:information]
      school.information = school_data[:information]
      school.save!
    end
    
    puts "Created fallback school: #{school.name} (#{school.latitude}, #{school.longitude}) - #{school.school_type&.name || 'No school type'}"
  end
end
