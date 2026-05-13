FactoryBot.define do
  factory :tag do
    sequence(:name) { |n| "tag-#{n}" }
    protected { false }
  end
end
