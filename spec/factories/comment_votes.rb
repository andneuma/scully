FactoryBot.define do
  factory :comment_vote do
    association :comment
    association :user
    vote_type { [1, -1].sample }

    trait :thumbs_up do
      vote_type { 1 }
    end

    trait :thumbs_down do
      vote_type { -1 }
    end
  end
end
