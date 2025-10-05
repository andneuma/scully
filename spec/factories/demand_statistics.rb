FactoryBot.define do
  factory :demand_statistic do
    association :school
    school_year { '25/26' }
    available_spots { 130 }
    first_choices { 200 }
    data_updated_at { Date.today }

    trait :oversubscribed do
      available_spots { 100 }
      first_choices { 300 }
    end

    trait :undersubscribed do
      available_spots { 200 }
      first_choices { 100 }
    end

    trait :no_data do
      available_spots { nil }
      first_choices { nil }
    end

    trait :previous_year do
      school_year { '24/25' }
    end
  end
end
