require "rails_helper"

RSpec.describe Tasks::ChangeStatus do
  it "does not materialize recurring events after the task scheduled date on activation" do
    user = create(:user)
    today = Time.zone.today
    scheduled_at = Time.zone.local(today.year, today.month, today.day, 10, 0, 0) + 2.days
    task = create(:task, user:, scheduled_at:)
    create(:recurrence_rule, task:, kind: "daily", interval: 1, starts_on: today)

    described_class.new(task:, status: "active").call

    expect(task.task_events.order(:scheduled_at).pluck(:scheduled_at).map(&:to_date)).to eq(
      [today, today + 1, today + 2]
    )
  end
end
