FactoryBot.define do
  factory :school do
    name { Faker::Company.name }
    address { "#{Faker::Address.street_address}, #{Faker::Address.city}" }
    website { "https://#{Faker::Internet.domain_name}" }
    open_school_date { nil }
    website_dates { nil }
    federal { false }
    latitude { nil }
    longitude { nil }

    # Skip geocoding callback in tests by default
    after(:build) do |school|
      school.define_singleton_method(:geocode_address) { }
    end

    trait :without_website do
      website { nil }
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
  end
end


