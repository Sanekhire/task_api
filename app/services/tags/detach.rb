module Tags
  class Detach
    def initialize(task:, tag:)
      @task = task
      @tag = tag
    end

    def call
      task.task_tags.find_by!(tag:).destroy!
    end

    private

    attr_reader :task, :tag
  end
end
