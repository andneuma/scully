FactoryBot.define do
  factory :school_type_degree do
    association :school_type
    association :degree
  end
end
