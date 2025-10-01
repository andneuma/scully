FactoryBot.define do
  factory :school do
    name { Faker::Company.name }
    address { "#{Faker::Address.street_address}, #{Faker::Address.city}" }
    website { "https://#{Faker::Internet.domain_name}" }
    last_checked { nil }

    trait :without_website do
      website { nil }
    end
  end
end


