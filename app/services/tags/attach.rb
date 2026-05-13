module Tags
  class Attach
    def initialize(task:, tag:)
      @task = task
      @tag = tag
    end

    def call
      TaskTag.find_or_create_by!(task:, tag:)
    end

    private

    attr_reader :task, :tag
  end
end
