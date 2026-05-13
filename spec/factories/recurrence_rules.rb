FactoryBot.define do
  factory :recurrence_rule do
    task
    kind { "daily" }
    interval { 1 }
    starts_on { task.scheduled_at.to_date }
  end
end
