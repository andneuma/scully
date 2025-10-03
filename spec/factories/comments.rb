FactoryBot.define do
  factory :comment do
    school { nil }
    user { nil }
    title { "MyString" }
    content { "MyText" }
    parent { nil }
  end
end
