module TaskEvents
  class ChangeStatus
    ALLOWED_TRANSITIONS = {
      "planned" => %w[in_progress done missed cancelled],
      "in_progress" => %w[done missed cancelled],
      "done" => [],
      "missed" => %w[in_progress done cancelled],
      "cancelled" => []
    }.freeze

    def initialize(task_event:, status:)
      @task_event = task_event
      @status = status
    end

    def call
      validate_transition!

      TaskEvent.transaction do
        task_event.update!(status:)
        complete_one_time_task if status == "done"
        task_event
      end
    end

    private

    attr_reader :task_event, :status

    def validate_transition!
      raise ArgumentError, "unknown task event status" unless TaskEvent::STATUSES.value?(status)
      return if task_event.status == status || ALLOWED_TRANSITIONS.fetch(task_event.status).include?(status)

      raise ArgumentError, "invalid task event status transition"
    end

    def complete_one_time_task
      task = task_event.task
      return unless task.one_time? && task.task_events.where.not(status: "done").none?

      task.update!(status: "completed")
    end
  end
end
