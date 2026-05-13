FactoryBot.define do
  factory :task do
    user
    title { "Check patient documents" }
    description { "Prepare task context" }
    scheduled_at { Time.zone.local(2026, 5, 13, 10, 0, 0) }
    status { "new" }

    trait :active do
      status { "active" }
    end
  end
end
