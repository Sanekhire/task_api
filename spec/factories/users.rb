FactoryBot.define do
  factory :user do
    sequence(:email) { |n| "user#{n}@example.test" }
    role { "user" }
  end
end
