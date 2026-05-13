class TaskEventSerializer
  include JSONAPI::Serializer

  attributes :task_id, :user_id, :scheduled_at, :title, :description, :status, :created_at, :updated_at
end
