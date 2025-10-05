# Degrees/Qualifications (Abschlüsse) seed data
# This will be implemented in the next phase
# 
# TODO: Create Degree model and migration
# TODO: Create SchoolTypeDegree join table (many-to-many relationship)
# 
# Planned structure:
# - Degree: id, name, abbreviation, description
# - SchoolTypeDegree: school_type_id, degree_id
#
# This will allow:
# - Filtering schools by achievable degrees
# - Displaying which degrees can be obtained at each school
# - Searching for schools that offer specific qualifications

def create_degrees
  degrees = [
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

  # Mapping of school types to degrees (based on TODOS.md)
  school_type_degrees = {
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

  puts "Degrees seed data prepared (not yet implemented)"
  puts "Run this after creating Degree model and SchoolTypeDegree join table"
  
  # Uncomment when models are ready:
  # degrees.each do |degree_attrs|
  #   degree = Degree.find_or_create_by(abbreviation: degree_attrs[:abbreviation]) do |d|
  #     d.name = degree_attrs[:name]
  #     d.description = degree_attrs[:description]
  #   end
  #   puts "✓ Degree: #{degree.abbreviation}"
  # end
  #
  # school_type_degrees.each do |school_type_name, degree_abbrevs|
  #   school_type = SchoolType.find_by(name: school_type_name)
  #   next unless school_type
  #   
  #   degree_abbrevs.each do |abbrev|
  #     degree = Degree.find_by(abbreviation: abbrev)
  #     next unless degree
  #     
  #     SchoolTypeDegree.find_or_create_by(
  #       school_type: school_type,
  #       degree: degree
  #     )
  #   end
  #   puts "✓ Mapped degrees for: #{school_type_name}"
  # end
end

# Don't call this yet - models need to be created first
# create_degrees
