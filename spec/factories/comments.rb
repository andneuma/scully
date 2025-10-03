FactoryBot.define do
  factory :comment do
    title { Faker::Lorem.sentence(word_count: 3) }
    content { Faker::Lorem.paragraph(sentence_count: 3) }
    association :school
    association :user
    parent { nil }

    trait :with_parent do
      parent { create(:comment, school: school, user: user) }
    end
  end
end