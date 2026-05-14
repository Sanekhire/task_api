module Tasks
  class ChangeStatus
    ALLOWED_TRANSITIONS = {
      "new" => %w[active cancelled archived],
      "active" => %w[completed cancelled archived],
      "completed" => %w[archived],
      "cancelled" => %w[archived],
      "archived" => []
    }.freeze

    def initialize(task:, status:)
      @task = task
      @status = status
    end

    def call
      validate_transition!

      Task.transaction do
        task.update!(status:)
        materialize_events if status == "active"
        task
      end
    end

    private

    attr_reader :task, :status

    def validate_transition!
      raise ArgumentError, "unknown task status" unless Task::STATUSES.value?(status)
      return if task.status == status || ALLOWED_TRANSITIONS.fetch(task.status).include?(status)

      raise ArgumentError, "invalid task status transition"
    end

    def materialize_events
      from = Time.zone.today
      to = [31.days.from_now.to_date, TaskEvents::Calendar.local_date(task.scheduled_at)].min
      return if to < from

      TaskEvents::MaterializeWindow.new(
        user: task.user,
        from:,
        to:,
        scope: Task.where(id: task.id)
      ).call
    end
  end
end
