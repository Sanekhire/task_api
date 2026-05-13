require "rails_helper"

RSpec.describe TaskEvents::MaterializeMissed do
  it "marks overdue unfinished events as missed" do
    user = create(:user)
    task = create(:task, :active, user:, scheduled_at: 2.days.ago)
    event = create(:task_event, task:, user:, scheduled_at: 1.day.ago, status: "planned")

    described_class.new(user:, from: 2.days.ago.to_date, to: Time.zone.today).call

    expect(event.reload).to be_status_missed
  end
end
