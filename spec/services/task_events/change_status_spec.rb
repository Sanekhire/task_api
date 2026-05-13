require "rails_helper"

RSpec.describe TaskEvents::ChangeStatus do
  it "completes a one-time task when its only event is done" do
    task = create(:task, :active)
    event = create(:task_event, task:)

    described_class.new(task_event: event, status: "done").call

    expect(task.reload).to be_status_completed
  end
end
