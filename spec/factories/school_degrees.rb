FactoryBot.define do
  factory :school_degree do
    association :school
    association :degree
  end
end
