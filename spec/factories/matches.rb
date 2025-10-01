FactoryBot.define do
  factory :match do
    association :school
    phrase { "Tag der offenen Tür" }
    url { "https://example.com" }
    found_at { Time.current }
    notified { false }
  end
end


