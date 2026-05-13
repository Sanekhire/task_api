require "rails_helper"

RSpec.describe TaskEvent, type: :model do
  it "requires event user to match task owner" do
    owner = create(:user)
    other_user = create(:user)
    task = create(:task, :active, user: owner)

    event = build(:task_event, task:, user: other_user)

    expect(event).not_to be_valid
    expect(event.errors[:user_id]).to be_present
  end

  it "allows rescheduling within the same Moscow date" do
    event = create(:task_event, scheduled_at: Time.zone.local(2026, 5, 13, 10))

    event.scheduled_at = Time.zone.local(2026, 5, 13, 14)

    expect(event).to be_valid
  end

  it "rejects rescheduling to another Moscow date" do
    event = create(:task_event, scheduled_at: Time.zone.local(2026, 5, 13, 10))

    event.scheduled_at = Time.zone.local(2026, 5, 14, 10)

    expect(event).not_to be_valid
    expect(event.errors[:scheduled_at]).to be_present
  end
end
