module Tasks
  class Update
    def initialize(task:, attributes:, recurrence_rule_attributes: nil)
      @task = task
      @attributes = attributes
      @recurrence_rule_attributes = recurrence_rule_attributes
    end

    def call
      validate_editable_status!

      Task.transaction do
        task.update!(attributes)
        update_recurrence_rule if recurrence_rule_attributes
        task
      end
    end

    private

    attr_reader :task, :attributes, :recurrence_rule_attributes

    def validate_editable_status!
      return if task.status_new?

      raise ArgumentError, "task fields can only be updated while task is new"
    end

    def update_recurrence_rule
      if recurrence_rule_attributes.blank?
        task.recurrence_rule&.destroy!
      elsif task.recurrence_rule
        task.recurrence_rule.update!(recurrence_rule_attributes)
      else
        task.create_recurrence_rule!(recurrence_rule_attributes)
      end
    end
  end
end
