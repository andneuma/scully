FactoryBot.define do
  factory :school do
    name { Faker::Company.name }
    address { "#{Faker::Address.street_address}, #{Faker::Address.city}" }
    website { "https://#{Faker::Internet.domain_name}" }
    open_school_date { nil }
    website_dates { nil }
    federal { false }

    trait :without_website do
      website { nil }
    end

    trait :federal do
      federal { true }
    end
  end
end


