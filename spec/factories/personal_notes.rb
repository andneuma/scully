FactoryBot.define do
  factory :personal_note do
    title { "My Personal Note" }
    text { "This is a sample personal note with rich text content." }
    public { false }
    shared_with_users { [2, 3] }
    association :school
    association :user

    trait :public do
      public { true }
      shared_with_users { [] }
    end

    trait :private do
      public { false }
      shared_with_users { [2, 3] }
    end
  end
end
