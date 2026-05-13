require "rails_helper"

RSpec.describe "API V1 TaskEvents", type: :request do
  it "updates copied event fields without changing the task" do
    event = create(:task_event, scheduled_at: Time.zone.local(2026, 5, 13, 10))

    patch "/api/v1/task_events/#{event.id}",
          params: {
            task_event: {
              title: "Updated event title",
              scheduled_at: "2026-05-13T14:00:00+03:00"
            }
          },
          headers: auth_headers(event.user)

    expect(response).to have_http_status(:ok)
    expect(event.reload.title).to eq("Updated event title")
    expect(event.task.title).not_to eq("Updated event title")
  end

  it "rejects moving an event to another date" do
    event = create(:task_event, scheduled_at: Time.zone.local(2026, 5, 13, 10))

    patch "/api/v1/task_events/#{event.id}",
          params: { task_event: { scheduled_at: "2026-05-14T10:00:00+03:00" } },
          headers: auth_headers(event.user)

    expect(response).to have_http_status(:unprocessable_content)
  end
end
