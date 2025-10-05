# Create consolidated school types based on Berlin school system
# These are the canonical school types that the importer will map to
def create_school_types
  school_types = [
    # General Education Schools
    {
      name: "Grundschule",
      text: "Primary school covering grades 1-6. No final qualification (transition school)."
    },
    {
      name: "Gymnasium",
      text: "Academic secondary school leading to Abitur after 12 years. Possible qualifications: Abitur, MSA, EBBR."
    },
    {
      name: "Integrierte Sekundarschule (ISS)",
      text: "Integrated secondary school combining different tracks. Leads to Abitur after 13 years. Possible qualifications: Abitur, MSA, EBBR, BBR."
    },
    {
      name: "Gemeinschaftsschule",
      text: "Community school with mixed-age learning. Leads to Abitur after 13 years. Possible qualifications: Abitur, MSA, EBBR, BBR."
    },
    {
      name: "Förderschule",
      text: "Special needs school for students with disabilities (consolidated from Lernen, Geistige Entwicklung, and Übrige). Possible qualifications: MSA, EBBR, BBR, BOA."
    },
    {
      name: "Freie Waldorfschule",
      text: "Waldorf school following alternative pedagogical approach. Possible qualifications vary."
    },
    
    # Vocational Schools (OSZ - Oberstufenzentrum)
    {
      name: "Berufliches Gymnasium",
      text: "Vocational upper secondary school leading to Abitur with vocational focus. Part of OSZ (Oberstufenzentrum)."
    },
    {
      name: "Berufsoberschule",
      text: "Vocational upper secondary school for students with completed vocational training. Leads to Abitur or Fachhochschulreife. Part of OSZ."
    },
    {
      name: "Fachoberschule",
      text: "Technical upper secondary school leading to Fachhochschulreife or MSA. Part of OSZ."
    },
    {
      name: "Berufsschule",
      text: "Vocational school providing dual education (school + apprenticeship). Can lead to BBR, EBBR, or MSA. Part of OSZ."
    },
    {
      name: "Berufsfachschule",
      text: "Full-time vocational school offering BBR, EBBR, MSA, or Fachhochschulreife. Part of OSZ. Consolidated from Berufsfachschule and Wirtschafts- u. Verwaltungsschule."
    },
    {
      name: "Fachschule",
      text: "Advanced vocational school for continuing education and specialization."
    }
  ]

  puts "Creating consolidated school types..."
  puts "=" * 50
  
  school_types.each do |type_attrs|
    school_type = SchoolType.find_or_create_by(name: type_attrs[:name]) do |st|
      st.text = type_attrs[:text]
    end
    
    if school_type.previously_new_record?
      puts "✓ Created: #{school_type.name}"
    else
      # Update text if it changed
      if school_type.text != type_attrs[:text]
        school_type.update(text: type_attrs[:text])
        puts "↻ Updated: #{school_type.name}"
      else
        puts "→ Exists: #{school_type.name}"
      end
    end
  end
  
  puts "=" * 50
  puts "Total school types: #{SchoolType.count}"
end
