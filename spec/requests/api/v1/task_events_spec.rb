require "rails_helper"

RSpec.describe "API V1 TaskEvents", type: :request do
  it "returns only current user events in a calendar window" do
    user = create(:user)
    other_user = create(:user)
    today = Time.zone.today
    scheduled_at = Time.zone.local(today.year, today.month, today.day, 10, 0, 0)
    event = create(:task_event, user:, task: create(:task, :active, user:, scheduled_at:), scheduled_at:)
    create(:task_event, user: other_user, task: create(:task, :active, user: other_user, scheduled_at:), scheduled_at:)

    get "/api/v1/task_events",
        params: { from: today.to_s, to: today.to_s },
        headers: auth_headers(user)

    expect(response).to have_http_status(:ok)
    expect(response.parsed_body.fetch("data").pluck("id")).to eq([event.id.to_s])
  end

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

  it "rejects field updates after the event leaves planned status" do
    event = create(:task_event, status: "in_progress")

    patch "/api/v1/task_events/#{event.id}",
          params: { task_event: { title: "Updated event title" } },
          headers: auth_headers(event.user)

    expect(response).to have_http_status(:bad_request)
    expect(event.reload.title).not_to eq("Updated event title")
  end

  it "changes status separately from generic update" do
    event = create(:task_event, status: "planned")

    patch "/api/v1/task_events/#{event.id}/status",
          params: { status: "in_progress" },
          headers: auth_headers(event.user)

    expect(response).to have_http_status(:ok)
    expect(event.reload).to be_status_in_progress
  end
end
