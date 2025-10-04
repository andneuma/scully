# Create default school types (without federal status - that's now a school attribute)
def create_school_types
  school_types = [
    { name: "Grundschule (staatlich)", text: "State primary school covering grades 1-4" },
    { name: "freie Grundschule", text: "Private primary school covering grades 1-4" },
    { name: "freie Schule mit Oberstufe", text: "Private school with upper secondary level" },
    { name: "Gymnasium", text: "Academic secondary school leading to Abitur" },
    { name: "Integrierte Sekundarstufe (ISS)", text: "Integrated secondary school combining different tracks" },
    { name: "Gemeinschaftsschule", text: "Community school with mixed-age learning" },
    { name: "Berufliches Gymnasium/Oberstufenzentrum (OSZ)", text: "Vocational upper secondary school" },
    { name: "Sonderpädagogische Schule", text: "Special needs school for students with disabilities" }
  ]

  school_types.each do |type_attrs|
    school_type = SchoolType.find_or_create_by(name: type_attrs[:name]) do |st|
      st.text = type_attrs[:text]
    end
    puts "School type: #{school_type.name}"
  end
end
