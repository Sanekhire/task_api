module TaskEvents
  class CreateOrUpdate
    def initialize(task_event:, attributes:)
      @task_event = task_event
      @attributes = attributes
    end

    def call
      validate_editable_status!

      task_event.update!(attributes)
      task_event
    end

    private

    attr_reader :task_event, :attributes

    def validate_editable_status!
      return if task_event.status_planned?

      raise ArgumentError, "task event fields can only be updated while task event is planned"
    end
  end
end
