FactoryBot.define do
  factory :degree do
    sequence(:abbreviation) { |n| "DEG#{n}" }
    sequence(:name) { |n| "Degree #{n}" }
    description { "A test degree" }
  end
end
