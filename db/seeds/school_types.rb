# Create consolidated school types based on Berlin school system
# These are the canonical school types that the importer will map to
def create_school_types
  school_types = [
    # Core school types for federal and private imports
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
