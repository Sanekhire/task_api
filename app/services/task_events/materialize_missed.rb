module TaskEvents
  class MaterializeMissed
    def initialize(user:, from: 31.days.ago.to_date, to: Time.zone.today, scope: Task.all)
      @user = user
      @from = from
      @to = to
      @scope = scope
    end

    def call
      MaterializeWindow.new(user:, from:, to:, scope:).call
      TaskEvent.where(user:).overdue.find_each { |event| event.update!(status: "missed") }
    end

    private

    attr_reader :user, :from, :to, :scope
  end
end
