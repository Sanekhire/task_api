module TaskEvents
  class CreateOrUpdate
    def initialize(task_event:, attributes:)
      @task_event = task_event
      @attributes = attributes
    end

    def call
      task_event.update!(attributes)
      task_event
    end

    private

    attr_reader :task_event, :attributes
  end
end
