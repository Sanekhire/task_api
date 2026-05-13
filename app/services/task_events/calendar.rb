module TaskEvents
  module Calendar
    TIME_ZONE = "Europe/Moscow".freeze

    module_function

    def zone
      ActiveSupport::TimeZone[TIME_ZONE]
    end

    def local_date(time)
      time.in_time_zone(TIME_ZONE).to_date
    end

    def at_task_time(task, date)
      base = task.scheduled_at.in_time_zone(TIME_ZONE)
      zone.local(date.year, date.month, date.day, base.hour, base.min, base.sec)
    end
  end
end
