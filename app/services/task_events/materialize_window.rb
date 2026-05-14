module TaskEvents
  class MaterializeWindow
    DEFAULT_DAYS = 31
    MAX_DAYS = 92

    def initialize(user:, from: nil, to: nil, scope: Task.all)
      @user = user
      @from = cast_date(from) || Time.zone.today
      @to = cast_date(to) || (@from + DEFAULT_DAYS.days)
      @scope = scope
    end

    def call
      validate_window!

      tasks.find_each do |task|
        occurrence_dates(task).each { |date| materialize_event(task, date) }
      end
    end

    private

    attr_reader :user, :from, :to, :scope

    def validate_window!
      raise ArgumentError, "from must be before to" if from > to
      raise ArgumentError, "window cannot exceed #{MAX_DAYS} days" if (to - from).to_i > MAX_DAYS
    end

    def tasks
      scope.where(user:).active_for_materialization.includes(:recurrence_rule)
    end

    def occurrence_dates(task)
      if task.recurring?
        recurring_dates(task)
      else
        one_time_date(task)
      end
    end

    def one_time_date(task)
      date = Calendar.local_date(task.scheduled_at)
      date.between?(from, to) ? [date] : []
    end

    def recurring_dates(task)
      rule = task.recurrence_rule
      start_date = [recurrence_start_date(task, rule), from].max
      end_date = [rule.ends_on, to, Calendar.local_date(task.scheduled_at)].compact.min
      return [] if start_date > end_date

      (start_date..end_date).select { |date| occurs_on?(rule, date, task) }
    end

    def occurs_on?(rule, date, task)
      case rule.kind
      when "daily"
        start_date = recurrence_start_date(task, rule)
        ((date - start_date).to_i % rule.interval).zero?
      when "monthly_day"
        date.day == rule.day_of_month
      when "specific_dates"
        rule.dates.include?(date)
      when "month_day_parity"
        date.day.public_send("#{rule.parity}?")
      else
        false
      end
    end

    def recurrence_start_date(task, rule)
      rule.starts_on || Calendar.local_date(task.created_at || Time.current)
    end

    def materialize_event(task, date)
      TaskEvent.find_or_create_by!(task:, scheduled_at: existing_or_new_time(task, date)) do |event|
        event.user = task.user
        event.title = task.title
        event.description = task.description
        event.status = "planned"
      end
    rescue ActiveRecord::RecordNotUnique
      existing_event(task, date)
    end

    def existing_or_new_time(task, date)
      existing_event(task, date)&.scheduled_at || Calendar.at_task_time(task, date)
    end

    def existing_event(task, date)
      TaskEvent.find_by(
        [
          "task_id = ? AND DATE(scheduled_at AT TIME ZONE 'UTC' AT TIME ZONE ?) = ?",
          task.id,
          Calendar::TIME_ZONE,
          date
        ]
      )
    end

    def cast_date(value)
      return if value.blank?

      value.respond_to?(:to_date) ? value.to_date : Date.iso8601(value)
    end
  end
end
