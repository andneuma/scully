FactoryBot.define do
  factory :subscription do
    association :user
    association :school
  end
end


