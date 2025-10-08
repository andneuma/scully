FactoryBot.define do
  factory :personal_note do
    title { "My Personal Note" }
    text { "This is a sample personal note with rich text content." }
    public { false }
    shared_with_users { [999] } # Use non-existent user ID to satisfy validation
    association :school
    association :user

    trait :public do
      public { true }
      shared_with_users { [] }
    end

    trait :private do
      public { false }
      shared_with_users { [] } # Private notes don't need shared users
    end
  end
end
