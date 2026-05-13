FactoryBot.define do
  factory :task_event do
    task
    user { task.user }
    scheduled_at { task.scheduled_at }
    title { task.title }
    description { task.description }
    status { "planned" }
  end
end
