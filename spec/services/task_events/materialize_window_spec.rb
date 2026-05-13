require "rails_helper"

RSpec.describe TaskEvents::MaterializeWindow do
  it "creates one event for a one-time active task" do
    user = create(:user)
    task = create(:task, :active, user:, scheduled_at: Time.zone.local(2026, 5, 13, 10))

    described_class.new(user:, from: "2026-05-13", to: "2026-05-13").call

    expect(task.task_events.count).to eq(1)
    expect(task.task_events.first).to have_attributes(
      user:,
      title: task.title,
      description: task.description,
      status: "planned"
    )
  end

  it "is idempotent for recurring tasks" do
    user = create(:user)
    task = create(:task, :active, user:, scheduled_at: Time.zone.local(2026, 5, 13, 10))
    create(:recurrence_rule, task:, kind: "daily", interval: 1, starts_on: Date.new(2026, 5, 13))

    2.times { described_class.new(user:, from: "2026-05-13", to: "2026-05-15").call }

    expect(task.task_events.order(:scheduled_at).pluck(:scheduled_at).map(&:to_date)).to eq(
      [Date.new(2026, 5, 13), Date.new(2026, 5, 14), Date.new(2026, 5, 15)]
    )
  end

  it "does not materialize inactive tasks" do
    user = create(:user)
    task = create(:task, user:, status: "completed", scheduled_at: Time.zone.local(2026, 5, 13, 10))

    described_class.new(user:, from: "2026-05-13", to: "2026-05-13").call

    expect(task.task_events).to be_empty
  end
end
