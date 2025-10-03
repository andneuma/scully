# Create default school types
def create_school_types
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
end
