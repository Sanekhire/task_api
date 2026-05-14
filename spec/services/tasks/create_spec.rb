require "rails_helper"

RSpec.describe Tasks::Create do
  it "does not materialize recurring events after the task scheduled date" do
    user = create(:user)
    today = Time.zone.today
    scheduled_at = Time.zone.local(today.year, today.month, today.day, 10, 0, 0) + 2.days

    task = described_class.new(
      user:,
      attributes: task_attributes(scheduled_at),
      recurrence_rule_attributes: daily_rule_attributes(today)
    ).call

    expect(task.task_events.order(:scheduled_at).pluck(:scheduled_at).map(&:to_date)).to eq(
      [today, today + 1, today + 2]
    )
  end

  it "does not materialize events when the task scheduled date is before today" do
    user = create(:user)

    task = described_class.new(
      user:,
      attributes: task_attributes(1.day.ago)
    ).call

    expect(task.task_events).to be_empty
  end

  def task_attributes(scheduled_at)
    {
      title: "Check patient documents",
      description: "Prepare task context",
      scheduled_at:,
      status: "active"
    }
  end

  def daily_rule_attributes(starts_on)
    {
      kind: "daily",
      interval: 1,
      starts_on:
    }
  end
end
