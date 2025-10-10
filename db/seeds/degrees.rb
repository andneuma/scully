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

  # Mapping of school types to degrees (based on Berlin school system graphic)
  # Source: https://www.berlin.de/sen/bildung/schule/bildungswege/berliner-schulsystem/
  school_type_degrees_mapping = {
    "Grundschule" => [],  # Transition school, no final qualifications
    "Gymnasium" => ["Abitur", "MSA"],  # MSA after grade 10, Abitur after grade 12
    "Integrierte Sekundarschule (ISS)" => ["Abitur", "MSA", "EBBR", "BBR"],  # All levels, Abitur after grade 13
    "Integrierte Sekundarschule (mit Oberstufe)" => ["Abitur", "MSA", "EBBR", "BBR"],  # ISS with Abitur capability
    "Integrierte Sekundarschule (ohne Oberstufe)" => ["MSA", "EBBR", "BBR"],  # ISS without Abitur capability
    "Gemeinschaftsschule" => ["Abitur", "MSA", "EBBR", "BBR"],  # All levels, Abitur after grade 13
    "Förderschule" => ["MSA", "EBBR", "BBR", "BOA"],  # Special education: all levels including BOA
    "Berufliches Gymnasium" => ["Abitur"],  # OSZ upper level: Abitur only (grades 11-13)
    "Berufsoberschule" => ["Abitur", "Fachhochschulreife"],  # OSZ: for students with completed vocational training
    "Fachoberschule" => ["Fachhochschulreife"],  # OSZ: Fachhochschulreife (not MSA - that's grade 10)
    "Berufsschule" => ["BBR", "EBBR", "MSA"],  # OSZ: dual education, various levels
    "Berufsfachschule" => ["BBR", "EBBR", "MSA", "Fachhochschulreife"],  # OSZ: full-time vocational
    "Fachschule" => [],  # OSZ: continuing education, no general school degrees
    "Freie Waldorfschule" => ["Abitur", "MSA"]  # Alternative pedagogy, Abitur and MSA possible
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
