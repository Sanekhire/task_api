module Tasks
  class Create
    def initialize(user:, attributes:, recurrence_rule_attributes: nil, tag_ids: [])
      @user = user
      @attributes = attributes
      @recurrence_rule_attributes = recurrence_rule_attributes
      @tag_ids = tag_ids
    end

    def call
      Task.transaction do
        task = user.tasks.create!(attributes)
        task.create_recurrence_rule!(recurrence_rule_attributes) if recurrence_rule_attributes.present?
        attach_tags(task)
        materialize_initial_events(task)
        task
      end
    end

    private

    attr_reader :user, :attributes, :recurrence_rule_attributes, :tag_ids

    def attach_tags(task)
      Tag.where(id: tag_ids).find_each { |tag| Tags::Attach.new(task:, tag:).call }
    end

    def materialize_initial_events(task)
      return unless task.status_active?

      from = Time.zone.today
      to = [31.days.from_now.to_date, TaskEvents::Calendar.local_date(task.scheduled_at)].min
      return if to < from

      TaskEvents::MaterializeWindow.new(user:, from:, to:, scope: Task.where(id: task.id)).call
    end
  end
end
