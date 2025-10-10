FactoryBot.define do
  factory :school do
    name { Faker::Company.name }
    address { "#{Faker::Address.street_address}, #{Faker::Address.city}" }
    school_website { "https://#{Faker::Internet.domain_name}" }
    open_school_date { nil }
    school_websites_open_school { [] }
    school_websites_sources { [] }
    federal { false }
    latitude { nil }
    longitude { nil }

    # Skip geocoding callback in tests by default
    after(:build) do |school|
      school.define_singleton_method(:geocode_address) { }
    end

    trait :without_website do
      school_website { nil }
    end

    trait :federal do
      federal { true }
    end
    
    trait :with_coordinates do
      latitude { Faker::Address.latitude }
      longitude { Faker::Address.longitude }
    end
    
    trait :with_geocoding do
      # Allow geocoding callback to run
      after(:build) do |school|
        school.singleton_class.send(:remove_method, :geocode_address) rescue nil
      end
    end
    
    trait :with_student_stats do
      students_count { 235 }
      students_stats_data do
        {
          "caption" => "Schülerschaft",
          "school_year" => "24/25",
          "source_url" => "https://www.bildung.berlin.de/Schulverzeichnis/schuelerschaft.aspx",
          "columns" => [
            {"name" => "Jahrgangsstufe", "type" => "text", "align" => "left"},
            {"name" => "Schüler*innen", "type" => "number", "align" => "right"}
          ],
          "rows" => [
            ["Klasse 5", 120],
            ["Klasse 6", 115]
          ]
        }
      end
    end
    
    trait :with_teacher_stats do
      teachers_count { 84 }
      teachers_stats_data do
        {
          "caption" => "Personal 2024/25",
          "school_year" => "24/25",
          "source_url" => "https://www.bildung.berlin.de/Schulverzeichnis/schulpersonal.aspx",
          "columns" => [
            {"name" => "Bezeichnung", "type" => "text", "align" => "left"},
            {"name" => "Weiblich (in %)", "type" => "percent", "align" => "right"},
            {"name" => "Männlich (in %)", "type" => "percent", "align" => "right"},
            {"name" => "Insgesamt", "type" => "number", "align" => "right"}
          ],
          "rows" => [
            ["Lehramtsanwärter/in", 75, 25, 4],
            ["Lehrkräfte", 63, 38, 80]
          ],
          "totals" => ["Insgesamt", "63 %", "37 %", 84]
        }
      end
    end

    trait :with_school_type do
      after(:create) do |school|
        school_type = create(:school_type)
        school.school_types << school_type
      end
    end

    trait :with_multiple_school_types do
      after(:create) do |school|
        school_type1 = create(:school_type, name: 'ISS')
        school_type2 = create(:school_type, name: 'Gemeinschaftsschule')
        school.school_types << [school_type1, school_type2]
      end
    end
  end
end


