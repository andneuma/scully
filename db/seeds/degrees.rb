# Degrees/Qualifications (Abschlüsse) seed data
# Based on Berlin school system structure from TODOS.md

def create_degrees
  puts "Creating degrees and mapping to school types..."
  puts "=" * 50
  
  # Create degrees with descriptions
  degrees_data = [
    {
      abbreviation: "Abitur",
      name: "Allgemeine Hochschulreife",
      description: "University entrance qualification. Required for admission to German universities."
    },
    {
      abbreviation: "MSA",
      name: "Mittlerer Schulabschluss",
      description: "Intermediate school leaving certificate. Equivalent to Realschulabschluss."
    },
    {
      abbreviation: "EBBR",
      name: "Erweiterte Berufsbildungsreife",
      description: "Extended vocational training readiness. Qualifies for vocational training programs."
    },
    {
      abbreviation: "BBR",
      name: "Berufsbildungsreife",
      description: "Vocational training readiness. Basic qualification for vocational training."
    },
    {
      abbreviation: "BOA",
      name: "Berufsorientierender Abschluss",
      description: "Career-orienting certificate for students with special educational needs."
    },
    {
      abbreviation: "Fachhochschulreife",
      name: "Fachhochschulreife",
      description: "University of applied sciences entrance qualification."
    }
  ]

  degrees_data.each do |degree_attrs|
    degree = Degree.find_or_create_by(abbreviation: degree_attrs[:abbreviation]) do |d|
      d.name = degree_attrs[:name]
      d.description = degree_attrs[:description]
    end
    
    if degree.previously_new_record?
      puts "✓ Created degree: #{degree.abbreviation} (#{degree.name})"
    else
      puts "→ Exists: #{degree.abbreviation}"
    end
  end

  # Mapping of school types to degrees (based on Berlin school system)
  school_type_degrees_mapping = {
    "Grundschule" => [],
    "Gymnasium" => ["Abitur", "MSA", "EBBR"],
    "Integrierte Sekundarschule (ISS)" => ["Abitur", "MSA", "EBBR", "BBR"],
    "Gemeinschaftsschule" => ["Abitur", "MSA", "EBBR", "BBR"],
    "Förderschule" => ["MSA", "EBBR", "BBR", "BOA"],
    "Berufliches Gymnasium" => ["Abitur"],
    "Berufsoberschule" => ["Abitur"],
    "Fachoberschule" => ["Fachhochschulreife"],
    "Berufsschule" => ["BBR", "EBBR", "MSA"],
    "Berufsfachschule" => ["BBR", "EBBR", "MSA"],
    "Fachschule" => [],
    "Freie Waldorfschule" => ["Abitur", "MSA"]
  }

  puts "\nMapping degrees to school types..."
  puts "-" * 50
  
  school_type_degrees_mapping.each do |school_type_name, degree_abbrevs|
    school_type = SchoolType.find_by(name: school_type_name)
    
    unless school_type
      puts "⚠ School type not found: #{school_type_name}"
      next
    end
    
    if degree_abbrevs.empty?
      puts "→ #{school_type_name}: No degrees (transition school)"
      next
    end
    
    degree_abbrevs.each do |abbrev|
      degree = Degree.find_by(abbreviation: abbrev)
      
      unless degree
        puts "⚠ Degree not found: #{abbrev}"
        next
      end
      
      school_type_degree = SchoolTypeDegree.find_or_create_by(
        school_type: school_type,
        degree: degree
      )
      
      if school_type_degree.previously_new_record?
        puts "✓ Mapped: #{school_type_name} → #{abbrev}"
      end
    end
  end
  
  puts "=" * 50
  puts "Total degrees: #{Degree.count}"
  puts "Total mappings: #{SchoolTypeDegree.count}"
end

create_degrees
