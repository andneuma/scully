FactoryBot.define do
  factory :school_type do
    sequence(:name) { |n| "School Type #{n}" }
    text { "Academic secondary school" }
  end
end
