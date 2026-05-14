module Tasks
  class WindowQuery
    DEFAULT_DAYS = 31
    MAX_DAYS = 92

    def initialize(scope:, from: nil, to: nil, statuses: [])
      @scope = scope
      @from = parse_date(from) || Time.zone.today
      @to = parse_date(to) || (@from + DEFAULT_DAYS.days)
      @statuses = Array(statuses).compact_blank
    end

    def call
      validate_window!

      base_relation = scope.left_joins(:task_events)
      relation = base_relation
                 .where(tasks: { scheduled_at: window_range })
                 .or(base_relation.where(task_events: { scheduled_at: window_range }))
                 .includes(:tags, :recurrence_rule, :task_events)
                 .distinct
      relation = relation.where(status: statuses) if statuses.present?
      relation.order(:scheduled_at)
    end

    private

    attr_reader :scope, :from, :to, :statuses

    def window_range
      from.all_day.begin..to.all_day.end
    end

    def validate_window!
      raise ArgumentError, "from must be before to" if from > to
      raise ArgumentError, "window cannot exceed #{MAX_DAYS} days" if (to - from).to_i > MAX_DAYS
      raise ArgumentError, "unknown statuses" if statuses.any? { |status| Task::STATUSES.values.exclude?(status) }
    end

    def parse_date(value)
      return if value.blank?

      Date.iso8601(value.to_s)
    rescue Date::Error
      raise ArgumentError, "invalid date"
    end
  end
end
