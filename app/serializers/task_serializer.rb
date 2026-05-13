class TaskSerializer
  include JSONAPI::Serializer

  attributes :title, :description, :scheduled_at, :status, :created_at, :updated_at

  belongs_to :user
  has_one :recurrence_rule
  has_many :tags
  has_many :task_events
end
